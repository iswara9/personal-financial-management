# Test Cases — Goals Screen
**Module:** Goals (List, Summary, Add, Edit, Status Management)  
**Version:** 1.0  
**Date:** 2026-11-12  
**Prepared by:** QA Team  
**App:** FinLife – Financial Management Dashboard

---

## Scope
Covers the Goals screen: summary row (In Progress / Completed / Total Target), goal cards (progress bar, linked balance, actions), the Goal Form (add/edit), and status transitions (IN_PROGRESS → COMPLETED, CANCELLED, REOPENED).

---

## Test Cases

### TC-GL-001 — Goals screen loads with summary row
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | App is open |

**Steps:**
1. Tap "Goals" in bottom navigation.

**Expected Result:**
- Goals screen renders with summary row at top.
- Summary row shows: "0 In Progress", "0 Completed", "Total Target: Rp 0".
- Empty state message shown in the goal list.
- FAB (+) is visible.

---

### TC-GL-002 — Add a new goal (happy path)
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | Goals screen is open |

**Steps:**
1. Tap FAB (+).
2. Enter name: "Emergency Fund".
3. Enter category: "Savings".
4. Enter target amount: "10000000".
5. Set start date: today.
6. Leave target date empty (optional).
7. Tap "Save".

**Expected Result:**
- Goal form closes and returns to Goals screen.
- "Emergency Fund" goal card is visible.
- Goal shows status IN_PROGRESS, target Rp 10.000.000, balance Rp 0.
- Progress bar shows 0%.
- Summary row updates: "1 In Progress".

---

### TC-GL-003 — Goal form validation — required fields
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | Goal form is open |

**Steps:**
1. Leave Name and Target Amount blank.
2. Tap "Save".

**Expected Result:**
- Validation errors shown: "Name is required", "Enter a valid amount".
- Form does not submit.

---

### TC-GL-004 — Goal form validation — zero amount
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Edge Case |
| **Precondition** | Goal form is open |

**Steps:**
1. Enter a name.
2. Enter "0" as target amount.
3. Tap "Save".

**Expected Result:**
- Validation error: "Enter a valid amount" (amount must be > 0).
- Form does not save.

---

### TC-GL-005 — Edit an existing goal
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | An IN_PROGRESS goal exists |

**Steps:**
1. Tap the edit icon (pencil) on a goal card.
2. Update the name to "Emergency Fund Updated".
3. Change target amount to "15000000".
4. Tap "Update".

**Expected Result:**
- Goal card shows updated name and target amount.
- Progress percentage recalculates based on new target.

---

### TC-GL-006 — Goal progress reflects linked investment balance
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Integration |
| **Precondition** | A goal with Rp 10,000,000 target exists; a contribution linked to this goal has been added in Investments |

**Steps:**
1. Add an investment contribution of Rp 3,000,000 linked to this goal.
2. Navigate to Goals screen.

**Expected Result:**
- Goal balance shows Rp 3.000.000.
- Progress bar shows 30%.
- Summary row Total Target remains unchanged.

---

### TC-GL-007 — Goal auto-completes when balance ≥ target
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Integration |
| **Precondition** | An IN_PROGRESS goal with target Rp 5,000,000 exists |

**Steps:**
1. Add a linked investment contribution ≥ Rp 5,000,000.
2. Navigate to Goals screen.

**Expected Result:**
- Goal status changes to "COMPLETED".
- Goal card shows a "Completed" badge or indicator.
- Summary row: In Progress decreases by 1, Completed increases by 1.

---

### TC-GL-008 — Show Completed toggle
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | At least 1 COMPLETED goal exists |

**Steps:**
1. Open Goals screen.
2. Observe that completed goals are hidden by default.
3. Tap "Show Completed" chip.
4. Observe list.
5. Tap "Show Completed" again to deselect.

**Expected Result:**
- By default, only IN_PROGRESS goals are shown.
- After enabling "Show Completed", completed goals are appended to the list.
- Disabling hides completed goals again.

---

### TC-GL-009 — Cancel an IN_PROGRESS goal
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | An IN_PROGRESS goal exists |

**Steps:**
1. Tap the Cancel action on a goal card.
2. Confirm the cancellation in the dialog.

**Expected Result:**
- Goal status changes to "CANCELLED".
- Goal disappears from the IN_PROGRESS list.
- Summary row: In Progress count decreases by 1.

---

### TC-GL-010 — Reopen a completed or cancelled goal
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | A COMPLETED or CANCELLED goal exists; "Show Completed" is enabled |

**Steps:**
1. Enable "Show Completed".
2. Tap the "Reopen" action on a completed goal.
3. Confirm in the dialog.

**Expected Result:**
- Goal status reverts to IN_PROGRESS.
- Goal moves back to the active list.
- Progress bar and balance are restored.

---

### TC-GL-011 — Delete a goal
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | A goal exists |

**Steps:**
1. Tap the Delete action on a goal card.
2. Confirm in the confirmation dialog.

**Expected Result:**
- Goal is permanently removed from the list.
- Summary row counts update.
- No orphaned investment records (contributions remain but lose goal linkage).

---

### TC-GL-012 — Goal with target date — overdue indicator
| Field | Detail |
|---|---|
| **Priority** | Low |
| **Type** | Functional |
| **Precondition** | A goal with a target date in the past exists |

**Steps:**
1. Create a goal with target date = yesterday.
2. Open Goals screen.

**Expected Result:**
- Goal card shows an overdue indicator (red text, icon, or badge).
- Goal remains IN_PROGRESS until manually completed or cancelled.

---

### TC-GL-013 — Summary row totals are correct
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Integration |
| **Precondition** | Multiple goals in various states exist |

**Steps:**
1. Create 3 IN_PROGRESS goals with targets 5M, 3M, 2M.
2. Complete 1 goal.
3. Cancel 1 goal.
4. Open Goals screen.

**Expected Result:**
- Summary row shows: "1 In Progress", "1 Completed".
- Total Target = sum of IN_PROGRESS and COMPLETED targets only (not CANCELLED).
  *(Verify exact business rule in the app.)*

---

### TC-GL-014 — Empty state on Goals screen
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Edge Case |
| **Precondition** | No goals exist |

**Steps:**
1. Open Goals screen.

**Expected Result:**
- Empty state widget shows (e.g. "No goals yet. Tap + to get started").
- Summary row shows zeros.
- No crash.

---

### TC-GL-015 — Progress bar clamps at 100%
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Edge Case |
| **Precondition** | A goal has linked balance > target (over-contributed) |

**Steps:**
1. Add contributions totaling more than the goal target.
2. Open Goals screen.

**Expected Result:**
- Progress bar shows 100% (does not exceed the bar boundary).
- Balance figure may show the over-contributed amount correctly.

---

## Total Test Cases: 15
| Priority | Count |
|---|---|
| High | 7 |
| Medium | 6 |
| Low | 1 |
| Edge Case | 1 (also Medium) |
