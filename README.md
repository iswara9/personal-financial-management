# FinLife

An offline-first personal finance app for a single household, built with
Flutter. Runs in the browser and on Android from one codebase.

Every number lives on the device: the browser build keeps its database in
IndexedDB via SQLite compiled to WebAssembly, and the Android build keeps it in
a local SQLite file. There is no server, no account and no sync — nothing is
ever sent anywhere.

## What it does

- **Transactions** against a cut-off-day financial period (default: the 25th),
  categorised by a two-level taxonomy built for an Indonesian household.
- **Needs / Wants / Invest** — every subcategory carries a classification, and
  the dashboard reports the proportions. Proportions only: no 50/30/20 target
  to be graded against.
- **Spending Planner** — one purpose, one pot of money. Set a lump-sum budget
  for a holiday or a wedding, itemise it, and every expense you tag rolls up
  against it.
- **Goals** for money being put aside, **Investments** for what it is put into,
  and a net worth that counts both.
- **Budgets**, recurring transactions, a grocery stock list, and CSV import.
- **A dashboard you arrange yourself** — drag sections into the order you want,
  hide the ones you don't, and set how wide each is.

## Running it

```bash
flutter pub get
flutter run -d chrome        # web
flutter run                  # Android device or emulator
```

The browser build needs two files in `web/`, both already committed:

- `sqlite3.wasm` — vendored from the `drift` package
- `drift_worker.js` — compiled from `tool/web_worker_entry.dart`:

  ```bash
  dart compile js tool/web_worker_entry.dart -o web/drift_worker.js -O2
  ```

### Code generation

Drift and Riverpod both generate code. Full runs can hang on this project
(analyzer/riverpod language-version mismatch), so build the file you changed:

```bash
dart run build_runner build --build-filter="lib/core/database/app_database.g.dart"
```

### Tests

```bash
flutter test test/features/
```

## Deployment

Pushing to `main` builds the web app and publishes it to GitHub Pages — see
[`.github/workflows/deploy-web.yml`](.github/workflows/deploy-web.yml). Turn it
on once under **Settings → Pages → Build and deployment → Source: GitHub
Actions**.

A deployed URL is only the app, never your data: the database is created fresh
in whichever browser opens it. That cuts both ways — **your records live in one
browser profile on one device.** Clearing site data for the page erases them,
and your phone and your laptop keep separate books. Export regularly.

GitHub Pages cannot send the `Cross-Origin-Opener-Policy` and
`Cross-Origin-Embedder-Policy` headers that SharedArrayBuffer needs, so the
database falls back to IndexedDB. That is the same mode `flutter run -d chrome`
uses, and everything works — it is just not the fastest storage drift offers.
For the headers (and a server you control), see `docs/deployment-docker.md`.
