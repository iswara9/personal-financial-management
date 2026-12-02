# Test Cases — Dashboard Screen
**Module:** Dashboard  
**Version:** 1.0  
**Date:** 2026-11-12  
**Prepared by:** QA Team  
**App:** FinLife – Financial Management Dashboard

---

## Scope
Covers the Dashboard screen: KPI tiles (Balance, Income, Expense, Savings Rate), period selector, expense breakdown chart, trend chart, recent expenses list, top expenses list, and goal progress section.

---

## Test Environment
| Field | Value |
|---|---|
| Platform | Chrome (Web) / Android |
| Flutter | 3.47.9 |
| Test Type | Functional, UI, Integration, Edge Case |

---

## Test Cases

### TC-DB-001 — Dashboard loads successfully on first launch
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | Fresh install; no transactions entered |

**Steps:**
1. Launch the app.
2. Observe the Dashboard screen.

**Expected Result:**
- Dashboard screen renders with no crash or error.
- AppBar shows "FinLife" title.
- Monthly/Yearly toggle is visible in AppBar.
- KPI tiles show Rp 0 for Income, Expense; Balance shows Opening Cash Balance from Settings.
- Recent Expenses section shows "No expenses yet" empty state.
- Top Expenses section shows "No data" empty state.
- Goal progress section shows "No goals" empty state.

---

### TC-DB-002 — Monthly / Yearly toggle switches view
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | Dashboard is open |

**Steps:**
1. Verify "Monthly" button is selected (default).
2. Tap "Yearly" button.
3. Observe KPI tiles and chart data.
4. Tap "Monthly" to revert.

**Expected Result:**
- Toggle switches between Monthly and Yearly without crash.
- KPI tile values update to reflect yearly vs monthly aggregation.
- Chart x-axis labels update accordingly.
- Switching back to Monthly restores monthly values.

---

### TC-DB-003 — Period selector dropdown
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | At least 2 financial periods exist (enter transactions across 2 months) |

**Steps:**
1. Tap the period dropdown on the Dashboard.
2. Select a previous period.
3. Observe KPI values and charts.

**Expected Result:**
- Dropdown lists all available periods (most recent first).
- Selecting a period filters all KPIs, charts, and lists to that period.
- Selected period is highlighted/shown in the dropdown field.

---

### TC-DB-004 — KPI tiles display correct values after adding transactions
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Integration |
| **Precondition** | Dashboard is open |

**Steps:**
1. Navigate to Transactions → Add an INCOME transaction for Rp 5,000,000.
2. Navigate to Transactions → Add an EXPENSE transaction for Rp 1,500,000.
3. Return to Dashboard.
4. Check all KPI tiles.

**Expected Result:**
- Income tile shows Rp 5.000.000.
- Expense tile shows Rp 1.500.000.
- Balance tile shows Opening Cash Balance + 5.000.000 − 1.500.000.
- Savings Rate tile shows ((5,000,000 − 1,500,000) / 5,000,000) × 100 = 70%.

---

### TC-DB-005 — Balance tile reflects opening balance
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Integration |
| **Precondition** | Settings has an Opening Cash Balance set (e.g. Rp 10,000,000) |

**Steps:**
1. Open Settings → Set Opening Cash Balance to Rp 10,000,000.
2. Return to Dashboard (no transactions).

**Expected Result:**
- Balance KPI tile shows Rp 10,000,000.

---

### TC-DB-006 — Expense breakdown chart renders with data
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | EXPENSE transactions across multiple categories exist |

**Steps:**
1. Add expense transactions in at least 3 different categories.
2. Open Dashboard.
3. Observe the expense breakdown chart.

**Expected Result:**
- Pie/bar chart renders with coloured segments per category.
- Legend shows category names with amounts.
- "Other" segment appears if more than N categories exist.
- Tapping a segment highlights it.

---

### TC-DB-007 — Trend chart renders monthly data
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | Transactions exist in at least 2 different periods |

**Steps:**
1. Add transactions across 2+ financial periods.
2. Open Dashboard.
3. Observe the trend chart.

**Expected Result:**
- Trend chart shows bars/lines for each period.
- Income bars and Expense bars are visually distinct colours.
- X-axis labels match period codes (e.g. "Nov-26", "Oct-26").

---

### TC-DB-008 — Recent expenses list shows top 5 recent
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | 6+ EXPENSE transactions in the current period |

**Steps:**
1. Add 6 expense transactions in the current period.
2. Open Dashboard.
3. Scroll to "Recent Expenses".

**Expected Result:**
- List shows maximum 5 items.
- Items are ordered by date descending (most recent first).
- Each item shows description, amount (formatted as Rp), and date.

---

### TC-DB-009 — Top expenses list shows highest amounts
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | 6+ EXPENSE transactions of varying amounts |

**Steps:**
1. Add expense transactions with varying amounts.
2. Open Dashboard, scroll to "Top Expenses".

**Expected Result:**
- List shows items sorted by amount descending.
- Highest amount transaction appears first.

---

### TC-DB-010 — Goals progress section shows in-progress goals
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Integration |
| **Precondition** | At least 1 IN_PROGRESS goal exists |

**Steps:**
1. Create a goal via Goals screen.
2. Return to Dashboard.
3. Observe Goals section.

**Expected Result:**
- Goal card shows goal name, target amount, current balance, progress bar.
- Progress percentage is correct: (current / target) × 100%.
- "Show Completed" toggle hides/shows completed goals.

---

### TC-DB-011 — Savings rate shows 0% when income is 0
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Edge Case |
| **Precondition** | Current period has EXPENSE transactions but no INCOME |

**Steps:**
1. Add only EXPENSE transactions in a period.
2. Open Dashboard.

**Expected Result:**
- Savings Rate tile shows "0%" or "N/A" without crashing.
- No division-by-zero error or NaN displayed.

---

### TC-DB-012 — Dashboard handles empty state gracefully
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Edge Case |
| **Precondition** | App installed fresh with no data |

**Steps:**
1. Open Dashboard.
2. Observe all sections.

**Expected Result:**
- No null pointer exception or blank white screens.
- Each empty section shows an appropriate empty-state widget (text or icon).
- KPI values default to Rp 0 or the opening cash balance.

---

### TC-DB-013 — Navigation from Dashboard to Transactions works
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | App is on Dashboard |

**Steps:**
1. Tap the Transactions item in bottom navigation bar.

**Expected Result:**
- Navigates to Transactions screen without crash.
- Back navigation returns to Dashboard.

---

## Total Test Cases: 13
| Priority | Count |
|---|---|
| High | 7 |
| Medium | 5 |
| Edge Case | 1 (also High) |
