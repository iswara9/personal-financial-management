# Test Cases — Settings Screen
**Module:** Settings (Financial Period, Opening Balance, Net Worth, Appearance)  
**Version:** 1.0  
**Date:** 2026-11-12  
**Prepared by:** QA Team  
**App:** FinLife – Financial Management Dashboard

---

## Scope
Covers the Settings screen: Cut-off Day, Opening Cash Balance, Opening Balance Date, Current Cash Balance, and any appearance/display settings.

---

## Test Cases

### TC-ST-001 — Settings screen loads successfully
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | App is open |

**Steps:**
1. Tap "Settings" in bottom navigation.

**Expected Result:**
- Settings screen renders with all sections visible.
- "Financial Period" section shows Cut-off Day.
- "Cash & Net Worth" section shows Opening Cash Balance, Opening Balance Date.
- No crash or error.

---

### TC-ST-002 — Change Cut-off Day
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | Settings screen is open |

**Steps:**
1. Tap "Cut-off Day" row.
2. In the dialog, change the day from the current value to 25.
3. Tap "Save" or "Confirm".

**Expected Result:**
- Dialog closes.
- Settings row subtitle updates to "Day 25 of each month".
- Dashboard now calculates periods with cutoff day 25.
- New period boundaries are reflected on the Dashboard period selector.

---

### TC-ST-003 — Cut-off Day dialog shows valid range 1–28
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | Cut-off Day dialog is open |

**Steps:**
1. Tap "Cut-off Day" row.
2. Observe the input options.

**Expected Result:**
- Allowed values are 1 to 28 only (to avoid end-of-month edge cases).
- Cannot enter 0, 29, 30, or 31.

---

### TC-ST-004 — Cut-off Day validation rejects invalid values
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Edge Case |
| **Precondition** | Cut-off Day dialog is open |

**Steps:**
1. Attempt to enter "0" as the cut-off day.
2. Attempt to enter "29" as the cut-off day.
3. Attempt to enter non-numeric characters.

**Expected Result:**
- Input is rejected or validation error is shown for each invalid value.
- Form does not save invalid cut-off days.

---

### TC-ST-005 — Change Opening Cash Balance
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | Settings screen is open |

**Steps:**
1. Tap "Opening Cash Balance" row.
2. Enter "10000000" in the dialog.
3. Tap "Save".

**Expected Result:**
- Settings row shows updated value: Rp 10.000.000.
- Dashboard Balance KPI tile updates to reflect the new opening balance.

---

### TC-ST-006 — Opening Cash Balance accepts only numeric input
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Edge Case |
| **Precondition** | Opening Cash Balance dialog is open |

**Steps:**
1. Enter "abc" in the balance field.
2. Tap "Save".

**Expected Result:**
- Non-numeric input is blocked (input formatter) or validation error shown.
- Balance is not updated with invalid value.

---

### TC-ST-007 — Opening Cash Balance can be set to 0
| Field | Detail |
|---|---|
| **Priority** | Low |
| **Type** | Edge Case |
| **Precondition** | Settings screen is open |

**Steps:**
1. Tap "Opening Cash Balance".
2. Enter "0".
3. Tap "Save".

**Expected Result:**
- Opening balance is saved as Rp 0.
- Dashboard Balance tile shows Rp 0 + net transactions.

---

### TC-ST-008 — Change Opening Balance Date
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | Settings screen is open |

**Steps:**
1. Tap "Opening Balance Date" row.
2. Select a date from the date picker (e.g. 1 Jan 2026).
3. Confirm.

**Expected Result:**
- Settings row shows the new date.
- Balance calculations that use the opening date are updated accordingly.

---

### TC-ST-009 — Settings persist across app restarts
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | Custom settings have been saved |

**Steps:**
1. Set Cut-off Day to 25.
2. Set Opening Cash Balance to Rp 5,000,000.
3. Restart the app (or reload the web page).
4. Open Settings screen.

**Expected Result:**
- Cut-off Day still shows 25.
- Opening Cash Balance still shows Rp 5.000.000.
- Settings are stored in the local database (not in-memory only).

---

### TC-ST-010 — Changing cut-off day does not corrupt existing transactions
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Integration |
| **Precondition** | Several transactions exist under old cut-off day (e.g. day 1) |

**Steps:**
1. Add transactions with cut-off day = 1 (default).
2. Go to Settings → Change Cut-off Day to 25.
3. Navigate to Dashboard.

**Expected Result:**
- Existing transactions remain intact in the database.
- Dashboard re-calculates period boundaries with the new cut-off day.
- No data loss or misassignment of existing transactions.

---

### TC-ST-011 — Current Cash Balance displays correct value
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Integration |
| **Precondition** | Opening balance and some transactions exist |

**Steps:**
1. Set Opening Cash Balance to Rp 10,000,000.
2. Add Income of Rp 5,000,000 and Expense of Rp 2,000,000.
3. Open Settings screen, observe "Current Cash Balance" row.

**Expected Result:**
- Current Cash Balance = 10,000,000 + 5,000,000 − 2,000,000 = Rp 13.000.000.
- Value updates as new transactions are added.

---

### TC-ST-012 — Settings screen handles no saved settings (default state)
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Edge Case |
| **Precondition** | Fresh app install; settings row not yet changed |

**Steps:**
1. Open Settings on a fresh install.

**Expected Result:**
- Default cut-off day is shown (e.g. Day 1).
- Default opening cash balance is Rp 0.
- No crash or null pointer exception.

---

## Total Test Cases: 12
| Priority | Count |
|---|---|
| High | 5 |
| Medium | 5 |
| Low | 1 |
| Edge Case | 1 (also Medium) |
