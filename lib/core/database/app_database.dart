// Run `flutter pub run build_runner build --delete-conflicting-outputs`
// after adding/changing tables to regenerate app_database.g.dart.

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'daos/bucket_list_dao.dart';
import 'daos/budget_dao.dart';
import 'daos/financial_period_dao.dart';
import 'daos/goal_dao.dart';
import 'daos/grocery_dao.dart';
import 'daos/investment_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/spending_bucket_dao.dart';
import 'daos/transaction_dao.dart';
import 'tables/bucket_list_items_table.dart';
import 'tables/bucket_lists_table.dart';
import 'tables/budgets_table.dart';
import 'tables/categories_table.dart';
import 'tables/financial_periods_table.dart';
import 'tables/goals_table.dart';
import 'tables/grocery_items_table.dart';
import 'tables/investment_records_table.dart';
import 'tables/investments_table.dart';
import 'tables/period_config_history_table.dart';
import 'tables/recurring_transactions_table.dart';
import 'tables/settings_table.dart';
import 'tables/subcategories_table.dart';
import 'tables/transactions_table.dart';
import 'views/bucket_list_progress_view.dart';
import 'views/goal_progress_view.dart';
import 'views/instrument_balance_view.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    SettingsTable,
    PeriodConfigHistoryTable,
    FinancialPeriodsTable,
    CategoriesTable,
    SubcategoriesTable,
    GoalsTable,
    InvestmentsTable,
    RecurringTransactionsTable,
    TransactionsTable,
    InvestmentRecordsTable,
    BudgetsTable,
    GroceryItemsTable,
    BucketListsTable,
    BucketListItemsTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 12;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes();
          await _createBucketListIndexes();
          await _createViews();
          await _createTriggers();
          await _seedSettings();
          await _seedCategories();
          await _seedSubcategories();
          // After seeding: the seeds are the taxonomy these indexes constrain.
          await _createTaxonomyIndexes();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(budgetsTable);
          }
          if (from < 3) {
            await _seedSubcategories();
          }
          if (from < 4) {
            // transaction_id becomes nullable so OPENING_BALANCE records can
            // book a pre-existing holding without any cash movement.
            // Rebuilding the table drops its triggers and indexes, and both
            // balance views changed, so all three are recreated afterwards.
            await customStatement('DROP TRIGGER IF EXISTS trg_ir_ai');
            await customStatement('DROP TRIGGER IF EXISTS trg_ir_au');
            await customStatement('DROP TRIGGER IF EXISTS trg_ir_ad');
            await customStatement('DROP VIEW IF EXISTS v_goal_progress');
            await customStatement('DROP VIEW IF EXISTS v_instrument_balance');

            // TableMigration is drift-experimental, but rebuilding the table
            // is what makes transaction_id nullable; pinned drift version.
            // ignore: experimental_member_use
            await m.alterTable(TableMigration(investmentRecordsTable));

            await _createIndexes();
            await _createViews();
            await _createTriggers();
          }
          if (from < 5) {
            await m.createTable(groceryItemsTable);
          }
          if (from < 6) {
            // Bucket lists. The tables come first: the new transactions column
            // references bucket_lists, and the new view reads both.
            await m.createTable(bucketListsTable);
            await m.createTable(bucketListItemsTable);
            await _addBucketListIdToTransactions();
            await _createBucketListIndexes();
            await _createViews();
          }
          if (from < 7) {
            // The spending_bucket columns. Seeding them is left to the v8
            // step below, which rewrites the taxonomy those buckets hang off.
            await _addSpendingBucketColumns();
          }
          if (from < 8) {
            // Category redesign. Order matters: the columns must exist before
            // the seeds write buckets into them, and categories must exist
            // before the subcategories that reference them.
            if (await _addSpendingBucketColumns()) {
              await _seedCategories();
              await _seedSubcategories();
              await _retireLegacyTaxonomy();
            }
          }
          if (from < 9) {
            await _addTransactionBucketColumn();
          }
          if (from < 10) {
            await _renameEntertainment();
          }
          if (from < 11) {
            await _addBucketListBudgetColumn();
            await _createViews();
          }
          if (from < 12) {
            // The taxonomy unique indexes. Declared since v1 as
            // `uniqueColumns` on the table classes, which drift never reads,
            // so they were never actually created — see CategoriesTable.
            await _createTaxonomyIndexes();
          }
        },
        beforeOpen: (details) async {
          // On web the database lives in the browser, where an upgrade can be
          // cut short — a tab closed mid-migration, or a worker still holding
          // the old connection — leaving user_version ahead of the schema that
          // actually exists. Re-asserting the schema on open repairs that.
          //
          // Every statement is IF NOT EXISTS, so this is a no-op on a healthy
          // database. It only adds what is missing: it will not rewrite a view
          // or trigger whose definition changed, which stays the job of an
          // explicit onUpgrade step.
          //
          // Each step is isolated. This is a repair pass, so one statement
          // failing on an odd database must not stop the rest from being
          // created — otherwise a single bad entity hides every table after it.
          await _repair('tables', () async {
            final migrator = createMigrator();
            for (final table in allTables) {
              await _repair(table.actualTableName, () async {
                await migrator.createTable(table);
              });
            }
          });
          // createTable adds a missing table but never a missing *column*, so
          // an added column needs its own check. This runs before the views,
          // which read it.
          await _repair(
            'transactions.bucket_list_id',
            _addBucketListIdToTransactions,
          );
          await _repair(
            'transactions.spending_bucket',
            _addTransactionBucketColumn,
          );
          await _repair('spending_bucket columns', () async {
            if (await _addSpendingBucketColumns()) {
              await _seedCategories();
              await _seedSubcategories();
              await _retireLegacyTaxonomy();
              await _renameEntertainment();
            }
          });
          await _repair('bucket list budget column', _addBucketListBudgetColumn);
          await _repair('indexes', _createIndexes);
          await _repair('bucket list indexes', _createBucketListIndexes);
          await _repair('taxonomy indexes', _createTaxonomyIndexes);
          await _repair('views', _createViews);
          await _repair('triggers', _createTriggers);
        },
      );

  /// Column names of [table], or an empty list when the table does not exist —
  /// PRAGMA table_info returns no rows in both cases, which is exactly the
  /// ambiguity that matters here: "no such column" and "no such table" must
  /// lead to different actions.
  Future<List<String>> _columnsOf(String table) async {
    final rows = await customSelect('PRAGMA table_info($table)').get();
    return rows.map((r) => r.read<String>('name')).toList();
  }

  /// Adds the spending_bucket columns if they are not already there.
  /// Safe to call on every open; a no-op once both exist.
  ///
  /// Returns false when a target table is absent altogether. That is not an
  /// error: `createAll`/`createTable` will build it from the current schema,
  /// which already declares the column — but ALTERing a table that does not
  /// exist would throw and abort the whole upgrade.
  Future<bool> _addSpendingBucketColumns() async {
    for (final table in ['categories', 'subcategories']) {
      final columns = await _columnsOf(table);
      if (columns.isEmpty) return false; // table itself is missing
      if (!columns.contains('spending_bucket')) {
        await customStatement(
          'ALTER TABLE $table ADD COLUMN spending_bucket TEXT',
        );
      }
    }
    return true;
  }

  /// Adds transactions.spending_bucket if it is not already there.
  /// Safe to call on every open; a no-op once the column exists.
  Future<void> _addTransactionBucketColumn() async {
    final columns = await _columnsOf('transactions');
    // Empty means the table is missing, not the column — see [_columnsOf].
    if (columns.isEmpty || columns.contains('spending_bucket')) return;
    await customStatement(
      'ALTER TABLE transactions ADD COLUMN spending_bucket TEXT',
    );
  }

  /// Adds bucket_lists.budget_amount — the plan's lump sum — if absent.
  ///
  /// Empty column list means the table itself is missing, not the column, so
  /// there is nothing to ALTER; createTable will build it already carrying the
  /// column. See [_columnsOf].
  Future<void> _addBucketListBudgetColumn() async {
    final columns = await _columnsOf('bucket_lists');
    if (columns.isEmpty || columns.contains('budget_amount')) return;
    await customStatement(
      'ALTER TABLE bucket_lists ADD COLUMN budget_amount INTEGER',
    );
  }

  /// Adds transactions.bucket_list_id if it is not already there.
  ///
  /// SQLite has no ADD COLUMN IF NOT EXISTS, so the column list is read first.
  /// Safe to call on every open: a no-op once the column exists.
  Future<void> _addBucketListIdToTransactions() async {
    final columns = await _columnsOf('transactions');
    // Empty means the table is missing, not the column — see [_columnsOf].
    if (columns.isEmpty || columns.contains('bucket_list_id')) return;
    await customStatement(
      'ALTER TABLE transactions ADD COLUMN bucket_list_id TEXT '
      'REFERENCES bucket_lists(bucket_list_id)',
    );
  }

  /// Runs one schema-repair step, reporting rather than rethrowing so a single
  /// failure cannot abort the rest of the pass.
  Future<void> _repair(String what, Future<void> Function() step) async {
    try {
      await step();
    } catch (e) {
      // ignore: avoid_print
      print('FinLife schema repair: "$what" failed: $e');
    }
  }

  // ── DAO accessors ────────────────────────────────────────────────────────

  late final settingsDao = SettingsDao(this);
  late final financialPeriodDao = FinancialPeriodDao(this);
  late final transactionDao = TransactionDao(this);
  late final investmentDao = InvestmentDao(this);
  late final goalDao = GoalDao(this);
  late final budgetDao = BudgetDao(this);
  late final groceryDao = GroceryDao(this);
  late final bucketListDao = BucketListDao(this);
  late final spendingBucketDao = SpendingBucketDao(this);

  // ── Schema helpers ───────────────────────────────────────────────────────

  static QueryExecutor _openConnection() => driftDatabase(
        name: 'finlife_db',
        web: DriftWebOptions(
          sqlite3Wasm: Uri.parse('sqlite3.wasm'),
          driftWorker: Uri.parse('drift_worker.js'),
        ),
      );

  Future<void> _createIndexes() async {
    // Partial unique index: (recurring_id, transaction_date) where recurring_id is not null
    await customStatement('''
      CREATE UNIQUE INDEX IF NOT EXISTS ux_tx_recurring
        ON transactions(recurring_id, transaction_date)
        WHERE recurring_id IS NOT NULL
    ''');
    await customStatement('''
      CREATE INDEX IF NOT EXISTS ix_tx_date
        ON transactions(transaction_date)
    ''');
    await customStatement('''
      CREATE INDEX IF NOT EXISTS ix_tx_period_type
        ON transactions(period_code, type)
    ''');
    await customStatement('''
      CREATE INDEX IF NOT EXISTS ix_ir_goal
        ON investment_records(goal_id)
    ''');
    // Partial: OPENING_BALANCE records carry a null transaction_id.
    await customStatement('''
      CREATE UNIQUE INDEX IF NOT EXISTS ix_ir_unique_tx
        ON investment_records(transaction_id)
        WHERE transaction_id IS NOT NULL
    ''');
  }

  /// Uniqueness for the category taxonomy.
  ///
  /// The importer can auto-create a category or subcategory and guards against
  /// duplicates with a LOWER(name) lookup before inserting. These indexes are
  /// what make that guard enforceable rather than merely conventional, so a
  /// future code path cannot slip a duplicate past it.
  ///
  /// LOWER(name) matches the importer's comparison exactly: without it the
  /// database would accept "Groceries" alongside "groceries" while the app
  /// treats them as the same category.
  ///
  /// Kept out of [_createIndexes] for the same reason as
  /// [_createBucketListIndexes]: that one runs inside the v4 step, against a
  /// v3 database where `categories` need not exist yet, and one failing
  /// CREATE INDEX there would abort the whole upgrade.
  Future<void> _createTaxonomyIndexes() async {
    await _createUniqueIndexIfClean(
      index: 'ux_categories_name_type',
      table: 'categories',
      columns: 'LOWER(name), type',
    );
    await _createUniqueIndexIfClean(
      index: 'ux_subcategories_category_name',
      table: 'subcategories',
      columns: 'category_id, LOWER(name)',
    );
  }

  /// Creates a unique index, but only if the data already satisfies it.
  ///
  /// These indexes landed after the app shipped, so a database in the field
  /// may already hold rows that violate them. Adding the index to a dirty
  /// table throws, and this runs on the upgrade path — an uncaught throw there
  /// would leave the app unable to open at all. A missing index only costs the
  /// extra enforcement, so skipping is strictly better than failing: the
  /// application-level guard in the importer still holds either way.
  Future<void> _createUniqueIndexIfClean({
    required String index,
    required String table,
    required String columns,
  }) async {
    // PRAGMA returns no rows for a missing table, which old schemas have.
    if ((await _columnsOf(table)).isEmpty) return;

    final duplicates = await customSelect(
      'SELECT 1 FROM $table GROUP BY $columns HAVING COUNT(*) > 1 LIMIT 1',
    ).get();
    if (duplicates.isNotEmpty) {
      // ignore: avoid_print
      print(
        'FinLife schema: skipping $index — $table already holds rows that '
        'would violate it. Deduplicate ($columns) to enable the constraint.',
      );
      return;
    }

    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS $index ON $table($columns)',
    );
  }

  /// Kept out of [_createIndexes] because that runs inside the v4 step too,
  /// where neither bucket_list_items nor transactions.bucket_list_id exists
  /// yet — one failing CREATE INDEX there would abort the whole upgrade.
  Future<void> _createBucketListIndexes() async {
    // Partial: only tagged transactions are of interest to a bucket list, and
    // the vast majority carry no tag at all.
    await customStatement('''
      CREATE INDEX IF NOT EXISTS ix_tx_bucket_list
        ON transactions(bucket_list_id)
        WHERE bucket_list_id IS NOT NULL
    ''');
    await customStatement('''
      CREATE INDEX IF NOT EXISTS ix_bli_list
        ON bucket_list_items(bucket_list_id)
    ''');
  }

  /// (Re)creates every view from its current definition.
  ///
  /// Each one is dropped first. `CREATE VIEW IF NOT EXISTS` is a no-op against
  /// a database that already has an older definition of the same name, so a
  /// view whose SELECT changes — v_bucket_list_progress gaining budget_amount,
  /// for one — would silently keep its stale shape on every existing install.
  /// Views carry no data, so dropping them costs nothing.
  Future<void> _createViews() async {
    await customStatement(kInstrumentBalanceViewDropSql);
    await customStatement(kInstrumentBalanceViewSql);
    await customStatement(kGoalProgressViewDropSql);
    await customStatement(kGoalProgressViewSql);
    await customStatement(kBucketListProgressViewDropSql);
    await customStatement(kBucketListProgressViewSql);
  }

  Future<void> _createTriggers() async {
    // These are the database backstop. Domain layer validates first
    // to show friendly messages before hitting these.
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_ir_ai
        AFTER INSERT ON investment_records
      BEGIN
        SELECT RAISE(ABORT, 'Withdrawal exceeds invested amount of the investment')
          WHERE (
            SELECT invested_amount FROM v_instrument_balance
            WHERE investment_id = NEW.investment_id
          ) < 0;
        SELECT RAISE(ABORT, 'Withdrawal exceeds current amount of the goal')
          WHERE NEW.goal_id IS NOT NULL
            AND (
              SELECT linked_balance FROM v_goal_progress
              WHERE goal_id = NEW.goal_id
            ) < 0;
      END
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_ir_au
        AFTER UPDATE OF record_type, amount, investment_id, goal_id
        ON investment_records
      BEGIN
        SELECT RAISE(ABORT, 'Withdrawal exceeds invested amount of the investment')
          WHERE (
            SELECT invested_amount FROM v_instrument_balance
            WHERE investment_id = NEW.investment_id
          ) < 0
          OR (
            SELECT invested_amount FROM v_instrument_balance
            WHERE investment_id = OLD.investment_id
          ) < 0;
        SELECT RAISE(ABORT, 'Withdrawal exceeds current amount of the goal')
          WHERE (
            NEW.goal_id IS NOT NULL
            AND (
              SELECT linked_balance FROM v_goal_progress
              WHERE goal_id = NEW.goal_id
            ) < 0
          )
          OR (
            OLD.goal_id IS NOT NULL
            AND (
              SELECT linked_balance FROM v_goal_progress
              WHERE goal_id = OLD.goal_id
            ) < 0
          );
      END
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS trg_ir_ad
        AFTER DELETE ON investment_records
      BEGIN
        SELECT RAISE(ABORT, 'Cannot remove a contribution that funds existing withdrawals')
          WHERE (
            SELECT invested_amount FROM v_instrument_balance
            WHERE investment_id = OLD.investment_id
          ) < 0
          OR (
            OLD.goal_id IS NOT NULL
            AND (
              SELECT linked_balance FROM v_goal_progress
              WHERE goal_id = OLD.goal_id
            ) < 0
          );
      END
    ''');
  }

  // ── Category taxonomy ────────────────────────────────────────────────────

  /// (categoryId, name, type, spendingBucket)
  ///
  /// Four expense categories keep the ids they had before the v8 redesign,
  /// because their names did not change and `categories` carries a
  /// UNIQUE(name, type) constraint that a fresh id would collide with.
  static const _kCategorySeed = <(String, String, String, String?)>[
    // INCOME is never bucketed — it is what gets allocated, not an allocation.
    ('cat_salary', 'Salary', 'INCOME', null),
    ('cat_freelance', 'Freelance', 'INCOME', null),
    ('cat_business', 'Business', 'INCOME', null),
    ('cat_other_income', 'Other Income', 'INCOME', null),

    // EXPENSE. The bucket here is only the fallback for a transaction saved
    // without a subcategory; the subcategory's own bucket wins.
    ('cat_transport', 'Transportation', 'EXPENSE', 'NEEDS'),
    ('cat_charity', 'Tax & Charity', 'EXPENSE', 'NEEDS'),
    ('cat_home_util', 'Home & Utilities', 'EXPENSE', 'NEEDS'),
    ('cat_living', 'Living Expenses', 'EXPENSE', 'NEEDS'),
    ('cat_health', 'Health & Development', 'EXPENSE', 'NEEDS'),
    ('cat_family_support', 'Family Support', 'EXPENSE', 'NEEDS'),
    ('cat_kids', 'Kids & Education', 'EXPENSE', 'NEEDS'),
    ('cat_fam_ent', 'Entertainment', 'EXPENSE', 'WANTS'),
    ('cat_gifts', 'Gifts', 'EXPENSE', 'WANTS'),
    // Unbucketed on purpose: a catch-all guessed into a bucket would quietly
    // skew the split, while a visible "Unclassified" slice invites a fix.
    ('cat_other_expense', 'Other Expense', 'EXPENSE', null),
  ];

  /// (subcategoryId, categoryId, name, spendingBucket)
  ///
  /// This is where classification really lives. The `sc_` prefix separates
  /// these from the pre-v8 `sub_` ids, which are retired rather than renamed.
  static const _kSubcategorySeed = <(String, String, String, String?)>[
    // ── Transportation ──────────────────────────────────────────────────
    ('sc_trn_fuel', 'cat_transport', 'Fuel / Gas', 'NEEDS'),
    ('sc_trn_public', 'cat_transport', 'Public Transportation', 'NEEDS'),
    ('sc_trn_maint', 'cat_transport', 'Car & Motorcycle Maintenance', 'NEEDS'),
    ('sc_trn_toll', 'cat_transport', 'Toll & Parking', 'NEEDS'),

    // ── Tax & Charity ───────────────────────────────────────────────────
    // Zakat is obligatory; Sedekah is voluntary and would be a want by the
    // commitment test, but is kept beside Zakat at the user's request.
    ('sc_tax_zakat', 'cat_charity', 'Zakat', 'NEEDS'),
    ('sc_tax_sedekah', 'cat_charity', 'Sedekah', 'NEEDS'),
    ('sc_tax_housing', 'cat_charity', 'Housing Tax', 'NEEDS'),
    ('sc_tax_vehicle', 'cat_charity', 'Vehicle Tax', 'NEEDS'),

    // ── Home & Utilities: committed recurring home costs ────────────────
    ('sc_hu_electric', 'cat_home_util', 'Electricity', 'NEEDS'),
    ('sc_hu_internet', 'cat_home_util', 'Home Internet', 'NEEDS'),
    ('sc_hu_mobile', 'cat_home_util', 'Mobile / Pulsa', 'NEEDS'),
    ('sc_hu_maint', 'cat_home_util', 'Home Maintenance', 'NEEDS'),
    // Covers the housing complex's security and cleaning dues.
    ('sc_hu_neighbor', 'cat_home_util', 'Neighborhood & Security Fees', 'NEEDS'),
    ('sc_hu_assistant', 'cat_home_util', 'Domestic Assistant', 'NEEDS'),

    // ── Living Expenses ─────────────────────────────────────────────────
    ('sc_liv_grocery', 'cat_living', 'Groceries & Home Meal', 'NEEDS'),
    ('sc_liv_office_meal', 'cat_living', 'Office Meal', 'NEEDS'),
    ('sc_liv_allowance', 'cat_living', 'Household Allowance', 'NEEDS'),
    ('sc_liv_clothing', 'cat_living', 'Clothing & Footwear', 'NEEDS'),
    ('sc_liv_stationery', 'cat_living', 'Stationery & Office Supplies', 'NEEDS'),
    // A banking cost rather than a tax, which is why it is not under charity.
    ('sc_liv_admin', 'cat_living', 'Admin / Transfer Fee', 'NEEDS'),

    // ── Health & Development ────────────────────────────────────────────
    ('sc_hlt_life_ins', 'cat_health', 'Life Insurance', 'NEEDS'),
    ('sc_hlt_vitamin', 'cat_health', 'Vitamin', 'NEEDS'),
    ('sc_hlt_doctor', 'cat_health', 'Doctor Visits & Medicine', 'NEEDS'),
    // Memberships and classes: a standing commitment, unlike the one-off gear
    // purchases that sit under Entertainment.
    ('sc_hlt_gym', 'cat_health', 'Gym & Fitness', 'NEEDS'),
    ('sc_hlt_courses', 'cat_health', 'Courses', 'NEEDS'),
    ('sc_hlt_books', 'cat_health', 'Books', 'NEEDS'),

    // ── Family Support ──────────────────────────────────────────────────
    // The reserve fund is a pot shared with siblings. Contributing to it is
    // an expense; what the fund later spends is NOT recorded again here.
    ('sc_fs_reserve', 'cat_family_support', "Father's Reserve Fund", 'NEEDS'),
    ('sc_fs_allowance', 'cat_family_support', "Father's Allowance", 'NEEDS'),
    ('sc_fs_other', 'cat_family_support', 'Other', 'NEEDS'),

    // ── Kids & Education ────────────────────────────────────────────────
    ('sc_kid_school', 'cat_kids', 'School Fees', 'NEEDS'),
    ('sc_kid_childcare', 'cat_kids', 'Childcare', 'NEEDS'),
    ('sc_kid_supplies', 'cat_kids', 'Kids Supplies', 'NEEDS'),

    // ── Entertainment: everything discretionary ─────────────────────────
    ('sc_ent_dining', 'cat_fam_ent', 'Dining Out', 'WANTS'),
    ('sc_ent_snack', 'cat_fam_ent', 'Snack', 'WANTS'),
    ('sc_ent_holiday', 'cat_fam_ent', 'Holiday Activity', 'WANTS'),
    ('sc_ent_weekend', 'cat_fam_ent', 'Weekend Activity', 'WANTS'),
    ('sc_ent_treatment', 'cat_fam_ent', 'Personal Treatment', 'WANTS'),
    ('sc_ent_gadgets', 'cat_fam_ent', 'Electronics & Gadgets', 'WANTS'),
    ('sc_ent_sports', 'cat_fam_ent', 'Sports & Fitness Equipment', 'WANTS'),

    // ── Gifts ───────────────────────────────────────────────────────────
    ('sc_gft_relatives', 'cat_gifts', 'For Relatives', 'WANTS'),
    ('sc_gft_events', 'cat_gifts', 'For Common Events', 'WANTS'),

    // ── Income subcategories, carried over unchanged ────────────────────
    ('sub_frl_project', 'cat_freelance', 'Project Payment', null),
    ('sub_frl_consult', 'cat_freelance', 'Consultation', null),
    ('sub_frl_royalty', 'cat_freelance', 'Royalties', null),
    ('sub_biz_sales', 'cat_business', 'Sales Revenue', null),
    ('sub_biz_service', 'cat_business', 'Service Revenue', null),
  ];

  /// Categories replaced by the v8 redesign. Deactivated, never deleted: a
  /// transaction may still point at one, and breaking that reference would
  /// corrupt history for the sake of tidiness.
  static const _kRetiredCategoryIds = [
    'cat_food',
    'cat_family',
    'cat_utilities',
    'cat_entertainment',
  ];

  Future<void> _seedSettings() async {
    final now = DateTime.now().toIso8601String();
    final defaults = {
      'cut_off_day': '25',
      'opening_cash_balance': '0',
      'opening_balance_date': DateTime.now().toIso8601String().substring(0, 10),
      'theme': 'light',
      'app_version': '1',
      'created_at': now,
    };
    for (final entry in defaults.entries) {
      await customStatement(
        'INSERT OR IGNORE INTO settings(setting_key, setting_value) VALUES(?, ?)',
        [entry.key, entry.value],
      );
    }
  }

  /// Seeds categories and their fallback buckets.
  ///
  /// Idempotent and non-destructive, because the beforeOpen repair pass runs
  /// it on every open: rows are inserted only if absent, and a bucket is only
  /// written where none is set, so a reclassification the user made by hand
  /// is never overwritten.
  Future<void> _seedCategories() async {
    for (final (id, name, type, bucket) in _kCategorySeed) {
      await customStatement(
        'INSERT OR IGNORE INTO categories'
        '(category_id, name, type, is_active, spending_bucket) VALUES(?,?,?,1,?)',
        [id, name, type, bucket],
      );
      if (bucket != null) {
        await customStatement(
          'UPDATE categories SET spending_bucket = ? '
          'WHERE category_id = ? AND spending_bucket IS NULL',
          [bucket, id],
        );
      }
    }
  }

  /// Seeds subcategories and their buckets. Same guarantees as
  /// [_seedCategories].
  Future<void> _seedSubcategories() async {
    for (final (subId, catId, name, bucket) in _kSubcategorySeed) {
      await customStatement(
        'INSERT OR IGNORE INTO subcategories'
        '(subcategory_id, category_id, name, is_active, spending_bucket) '
        'VALUES(?,?,?,1,?)',
        [subId, catId, name, bucket],
      );
      if (bucket != null) {
        await customStatement(
          'UPDATE subcategories SET spending_bucket = ? '
          'WHERE subcategory_id = ? AND spending_bucket IS NULL',
          [bucket, subId],
        );
      }
    }
  }

  /// Deletes every financial record, keeping categories, sub-categories and
  /// settings so a corrected spreadsheet can be imported straight back in.
  ///
  /// Order matters and is the reverse of the dependency graph: investment
  /// records point at transactions, goals and investments; bucket list items
  /// point at both their list and a transaction; transactions point at bucket
  /// lists. Deleting a parent first would leave dangling references.
  ///
  /// Financial periods are kept — they are derived from the cutoff day and
  /// are recreated on demand, so dropping them would gain nothing.
  Future<void> resetFinancialRecords() async {
    await transaction(() async {
      for (final stmt in [
        // Withdrawals go first. The AFTER DELETE trigger on
        // investment_records re-checks the instrument balance after every
        // single row, so removing a contribution while the withdrawals it
        // funded are still there drives the balance negative and aborts the
        // whole reset. With the withdrawals gone, nothing left can overdraw.
        "DELETE FROM investment_records WHERE record_type = 'WITHDRAWAL'",
        'DELETE FROM investment_records',
        'DELETE FROM bucket_list_items',
        'UPDATE transactions SET bucket_list_id = NULL',
        'DELETE FROM transactions',
        'DELETE FROM bucket_lists',
        'DELETE FROM investments',
        'DELETE FROM goals',
        'DELETE FROM budgets',
        'DELETE FROM recurring_transactions',
      ]) {
        await customStatement(stmt);
      }
    });
  }

  /// Renames "Family Entertainment" to "Entertainment".
  ///
  /// `categories` carries UNIQUE(name, type) and the retired pre-v8 category
  /// is literally called "Entertainment", so the name has to be freed first.
  /// That row is deleted when nothing references it, and renamed out of the
  /// way otherwise — a transaction's history is never broken for the sake of
  /// a label.
  ///
  /// Idempotent: returns immediately once the rename has happened, so the
  /// beforeOpen repair pass can call it on every open.
  Future<void> _renameEntertainment() async {
    if ((await _columnsOf('categories')).isEmpty) return;

    final target = await customSelect(
      "SELECT name FROM categories WHERE category_id = 'cat_fam_ent'",
    ).get();
    if (target.isEmpty) return; // nothing to rename yet
    if (target.first.read<String>('name') == 'Entertainment') return; // done

    final legacy = await customSelect(
      "SELECT 1 FROM categories WHERE category_id = 'cat_entertainment'",
    ).get();
    if (legacy.isNotEmpty) {
      final refs = await customSelect('''
        SELECT COUNT(*) AS n FROM transactions
        WHERE category_id = 'cat_entertainment'
           OR subcategory_id IN (
                SELECT subcategory_id FROM subcategories
                WHERE category_id = 'cat_entertainment')
      ''').getSingle();

      if (refs.read<int>('n') == 0) {
        await customStatement(
          "DELETE FROM subcategories WHERE category_id = 'cat_entertainment'",
        );
        await customStatement(
          "DELETE FROM categories WHERE category_id = 'cat_entertainment'",
        );
      } else {
        await customStatement(
          "UPDATE categories SET name = 'Entertainment (old)' "
          "WHERE category_id = 'cat_entertainment'",
        );
      }
    }

    await customStatement(
      "UPDATE categories SET name = 'Entertainment' "
      "WHERE category_id = 'cat_fam_ent'",
    );
  }

  /// Hides the pre-v8 expense taxonomy from the pickers without deleting it.
  ///
  /// Income subcategories are excluded: the income side did not change, and
  /// its `sub_` ids are still live members of [_kSubcategorySeed].
  Future<void> _retireLegacyTaxonomy() async {
    await customStatement(
      'UPDATE categories SET is_active = 0 WHERE category_id IN '
      "('${_kRetiredCategoryIds.join("','")}')",
    );
    await customStatement('''
      UPDATE subcategories SET is_active = 0
      WHERE subcategory_id LIKE 'sub_%'
        AND subcategory_id NOT LIKE 'sub_frl_%'
        AND subcategory_id NOT LIKE 'sub_biz_%'
    ''');
  }
}
