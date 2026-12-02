# Test Cases — Transactions Screen
**Module:** Transactions (List, Add, Edit, Delete, Search, Recurring)  
**Version:** 1.0  
**Date:** 2026-11-12  
**Prepared by:** QA Team  
**App:** FinLife – Financial Management Dashboard

---

## Scope
Covers the Transactions screen (list + KPIs), Add/Edit Transaction form, search and filter, and the Recurring Transactions sub-module (list + form).

---

## Test Cases

### TC-TX-001 — Transactions screen loads with tabs
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | App is open |

**Steps:**
1. Tap "Transactions" in bottom navigation.

**Expected Result:**
- Transactions screen renders with two tabs: "All Transactions" and "Recurring".
- KPI bar at top shows Income, Expense, Balance for current period.
- FAB (+ button) is visible.

---

### TC-TX-002 — Add an EXPENSE transaction (happy path)
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | At least 1 Expense category exists (seeded by default) |

**Steps:**
1. Tap the FAB (+) on Transactions screen.
2. Select type "Expense" (default).
3. Enter description: "Lunch".
4. Enter amount: "50000".
5. Select date: today.
6. Select a category (e.g. "Food").
7. Tap "Save".

**Expected Result:**
- Form closes and returns to Transactions list.
- "Lunch" appears in the Expenses tab with amount Rp 50.000.
- KPI bar updates: Expense increases by Rp 50.000.

---

### TC-TX-003 — Add an INCOME transaction (happy path)
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | At least 1 Income category exists |

**Steps:**
1. Tap FAB (+).
2. Switch type to "Income".
3. Enter description: "Salary".
4. Enter amount: "5000000".
5. Select a category (e.g. "Salary").
6. Tap "Save".

**Expected Result:**
- "Salary" appears in the Income tab with amount Rp 5.000.000.
- KPI bar Income value increases by Rp 5.000.000.

---

### TC-TX-004 — Form validation — required fields
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | Transaction form is open |

**Steps:**
1. Open Add Transaction form.
2. Leave all fields blank.
3. Tap "Save".

**Expected Result:**
- Form does not submit.
- Validation error messages appear on required fields (Description, Amount).
- Amount field shows "Enter a valid amount" or similar.

---

### TC-TX-005 — Amount field rejects non-numeric input
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Edge Case |
| **Precondition** | Transaction form is open |

**Steps:**
1. Open Add Transaction form.
2. Enter "abc" in the Amount field.
3. Tap "Save".

**Expected Result:**
- Non-numeric characters are either blocked by input formatter or trigger a validation error.
- Form does not submit with invalid amount.

---

### TC-TX-006 — Amount field rejects zero and negative values
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Edge Case |
| **Precondition** | Transaction form is open |

**Steps:**
1. Open Add Transaction form.
2. Enter "0" in Amount field, fill other fields.
3. Tap "Save".

**Expected Result:**
- Validation error: "Enter a valid amount" (amount must be > 0).
- Form does not submit.

---

### TC-TX-007 — Edit an existing transaction
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | At least 1 transaction exists |

**Steps:**
1. Long-press or tap edit icon on a transaction in the list.
2. Modify the description to "Lunch Updated".
3. Change the amount to "75000".
4. Tap "Update".

**Expected Result:**
- Transaction in the list shows updated description "Lunch Updated".
- Amount shows Rp 75.000.
- KPI bar reflects the updated amount.

---

### TC-TX-008 — Delete a transaction
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | At least 1 transaction exists |

**Steps:**
1. Long-press or tap delete icon on a transaction.
2. Confirm deletion in the confirmation dialog.

**Expected Result:**
- Transaction is removed from the list.
- KPI bar values are updated to reflect the deletion.
- Undo/snackbar confirmation appears (if implemented).

---

### TC-TX-009 — Search transactions by description
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | Multiple transactions exist with different descriptions |

**Steps:**
1. Tap the search icon or search field on Transactions screen.
2. Type "Lunch".

**Expected Result:**
- List filters to show only transactions containing "Lunch" in the description.
- Other transactions are hidden.
- Clearing search restores full list.

---

### TC-TX-010 — Expense/Income tabs show correct type
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | Both INCOME and EXPENSE transactions exist |

**Steps:**
1. Open Transactions screen.
2. Tap "Expenses" tab.
3. Observe list.
4. Tap "Income" tab.
5. Observe list.

**Expected Result:**
- Expenses tab shows only EXPENSE type transactions.
- Income tab shows only INCOME type transactions.
- No cross-contamination between tabs.

---

### TC-TX-011 — Category filter works correctly
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | Transactions in multiple categories exist |

**Steps:**
1. Open Transactions screen.
2. Tap category filter / dropdown.
3. Select "Food" category.

**Expected Result:**
- List shows only transactions with category "Food".
- Transactions from other categories are hidden.

---

### TC-TX-012 — Category and subcategory dropdowns are linked
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | A category with subcategories exists |

**Steps:**
1. Open Add Transaction form.
2. Select a category that has subcategories.
3. Observe the subcategory dropdown.
4. Change to a category with no subcategories.

**Expected Result:**
- Subcategory dropdown populates with subcategories of the selected category.
- Changing category clears the subcategory selection.
- Category with no subcategories hides or empties the subcategory dropdown.

---

### TC-TX-013 — Transactions are period-scoped
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Integration |
| **Precondition** | Transactions in two different periods exist |

**Steps:**
1. Open Transactions screen for current period.
2. Navigate Dashboard period selector to a previous period.
3. Return to Transactions screen.

**Expected Result:**
- Transactions shown match the currently selected financial period.
- Switching periods on Dashboard updates the Transactions list.

---

### TC-TX-014 — Empty state shown when no transactions
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Edge Case |
| **Precondition** | No transactions in the current period |

**Steps:**
1. Open Transactions screen in a period with no data.

**Expected Result:**
- Both tabs show an empty state message/icon.
- No crash or null pointer exception.

---

## Recurring Transactions Sub-module

### TC-TX-015 — Navigate to Recurring Transactions
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | Transactions screen is open |

**Steps:**
1. Tap the recurring icon (repeat/schedule icon) in the AppBar.

**Expected Result:**
- Navigates to Recurring Transactions screen.
- Shows list of rules or empty state.

---

### TC-TX-016 — Add a recurring rule (happy path)
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | Recurring Transactions screen is open |

**Steps:**
1. Tap FAB (+) or "New Rule" button.
2. Enter description: "Internet Bill".
3. Set type: "Expense".
4. Set amount: "300000".
5. Set frequency: "MONTHLY".
6. Set start date: 1st of current month.
7. Select a category.
8. Tap "Save".

**Expected Result:**
- Rule appears in the Recurring Transactions list.
- Rule shows description, frequency, next run date, amount.

---

### TC-TX-017 — Recurring rule validation
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | Recurring form is open |

**Steps:**
1. Leave Description and Amount blank.
2. Tap "Save".

**Expected Result:**
- Validation errors shown on required fields.
- Form does not save empty rule.

---

### TC-TX-018 — Recurring rule generates transactions on catch-up
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Integration |
| **Precondition** | A MONTHLY recurring rule with start date in the current period exists |

**Steps:**
1. Create a recurring rule with start date in the past.
2. Restart the app (triggers catch-up service).
3. Open Transactions list.

**Expected Result:**
- One EXPENSE transaction is auto-generated for the recurring rule.
- Transaction matches description and amount of the rule.

---

## Total Test Cases: 18
| Priority | Count |
|---|---|
| High | 10 |
| Medium | 7 |
| Edge Case | 1 (also Medium) |
