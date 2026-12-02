# Test Cases — Investments Screen
**Module:** Investments (Instruments, Records, KPIs, Form)  
**Version:** 1.0  
**Date:** 2026-11-12  
**Prepared by:** QA Team  
**App:** FinLife – Financial Management Dashboard

---

## Scope
Covers the Investments screen: KPI tiles (Total Invested, Allocated, Unallocated), Instruments tab, Records tab, and the Investment Form (new record, new instrument, inline instrument dialog).

---

## Test Cases

### TC-INV-001 — Investments screen loads with tabs
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | App is open |

**Steps:**
1. Tap "Investments" in bottom navigation.

**Expected Result:**
- Investments screen renders with KPI row and two tabs: "Instruments" and "Records".
- KPI tiles show Rp 0 for Total, Allocated, Unallocated (fresh state).
- FAB (+) is visible.

---

### TC-INV-002 — Add a new investment instrument (happy path)
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | Investment Form is open (New Instrument mode) |

**Steps:**
1. Tap FAB on Investments screen.
2. Switch to "New Instrument" segment.
3. Enter name: "BBCA Stock".
4. Select type: "Stock".
5. Enter notes: "Long-term hold".
6. Tap "Save Instrument".

**Expected Result:**
- Form closes and returns to Investments screen.
- "BBCA Stock" appears in the Instruments tab.
- KPI totals remain unchanged (no contributions yet).

---

### TC-INV-003 — Add a contribution record (happy path)
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | At least 1 investment instrument exists |

**Steps:**
1. Tap FAB.
2. Stay in "New Record" mode.
3. Select record type: "Contribution".
4. Select instrument: "BBCA Stock".
5. Set date: today.
6. Enter amount: "2000000".
7. Tap "Save Record".

**Expected Result:**
- Record appears in the Records tab showing instrument name, date, amount, type "CONTRIBUTION".
- KPI: Total Invested increases by Rp 2.000.000.
- A corresponding INVESTMENT_CONTRIBUTION transaction is created in Transactions.

---

### TC-INV-004 — Add a withdrawal record
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | An instrument with a prior contribution exists |

**Steps:**
1. Tap FAB.
2. Select record type: "Withdrawal".
3. Select instrument.
4. Enter amount: "500000".
5. Tap "Save Record".

**Expected Result:**
- Withdrawal record appears in Records tab.
- Instrument balance in Instruments tab is reduced.
- An INVESTMENT_WITHDRAWAL transaction is created.

---

### TC-INV-005 — Investment form validation — missing instrument
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | Investment form is open in New Record mode |

**Steps:**
1. Leave instrument dropdown empty.
2. Enter a valid amount.
3. Tap "Save Record".

**Expected Result:**
- Validation error: "Please select an instrument".
- Form does not save.

---

### TC-INV-006 — Investment form validation — missing amount
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | Investment form is open |

**Steps:**
1. Select an instrument.
2. Leave amount blank.
3. Tap "Save Record".

**Expected Result:**
- Validation error: "Enter a valid amount".
- Form does not save.

---

### TC-INV-007 — Add instrument inline from record form
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | Investment form is open in New Record mode |

**Steps:**
1. Tap the "+" icon next to the instrument dropdown.
2. Enter instrument name: "Reksa Dana XYZ".
3. Select type: "Mutual Fund".
4. Tap "Add".

**Expected Result:**
- Dialog closes.
- New instrument "Reksa Dana XYZ" is auto-selected in the dropdown.
- Record can now be saved with this instrument.

---

### TC-INV-008 — Instruments tab shows balance per instrument
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Functional |
| **Precondition** | Multiple instruments with contributions and withdrawals |

**Steps:**
1. Add contributions and withdrawals for multiple instruments.
2. Open Investments screen, Instruments tab.

**Expected Result:**
- Each instrument card shows: name, type, invested amount = contributions − withdrawals.
- Net amounts are correct.

---

### TC-INV-009 — Records tab shows all investment records
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Functional |
| **Precondition** | Multiple records exist |

**Steps:**
1. Open Investments → Records tab.

**Expected Result:**
- All records listed with: instrument name, record type, date, amount.
- CONTRIBUTION and WITHDRAWAL records are visually differentiated.
- Records sorted by date descending.

---

### TC-INV-010 — KPI tiles show correct totals
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Integration |
| **Precondition** | Multiple contributions and withdrawals across instruments; some linked to goals |

**Steps:**
1. Add contributions and withdrawals.
2. Link some contributions to goals.
3. Open Investments screen.

**Expected Result:**
- Total Invested = sum(all contributions) − sum(all withdrawals).
- Allocated = sum(contributions linked to goals) − sum(withdrawals linked to goals).
- Unallocated = Total − Allocated.
- Values match across reload.

---

### TC-INV-011 — Contribution linked to a goal
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Integration |
| **Precondition** | An IN_PROGRESS goal exists |

**Steps:**
1. Add a contribution record.
2. In the "Goal" dropdown, select an existing goal.
3. Save.

**Expected Result:**
- Record is saved with goal linkage.
- Goal progress on Goals screen increases by the contribution amount.

---

### TC-INV-012 — Goal auto-completes when target reached
| Field | Detail |
|---|---|
| **Priority** | High |
| **Type** | Integration |
| **Precondition** | A goal with target Rp 1,000,000 exists in IN_PROGRESS status |

**Steps:**
1. Add a contribution of Rp 1,000,000 linked to that goal.
2. Navigate to Goals screen.

**Expected Result:**
- Goal status changes to "COMPLETED".
- Goal card shows completion date.

---

### TC-INV-013 — Instrument with no records shows zero balance
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Edge Case |
| **Precondition** | An instrument exists with no records |

**Steps:**
1. Create an instrument without adding any records.
2. Open Instruments tab.

**Expected Result:**
- Instrument is shown with Rp 0 invested amount.
- No crash or negative value.

---

### TC-INV-014 — Investment type dropdown shows all types
| Field | Detail |
|---|---|
| **Priority** | Low |
| **Type** | Functional |
| **Precondition** | Investment form open — New Instrument mode |

**Steps:**
1. Tap the Type dropdown in the instrument form.

**Expected Result:**
- Dropdown shows all types: Mutual Fund, Gold, Deposit, Stock, Bond, Other.

---

### TC-INV-015 — Empty state on Instruments tab (no instruments)
| Field | Detail |
|---|---|
| **Priority** | Medium |
| **Type** | Edge Case |
| **Precondition** | No instruments have been added |

**Steps:**
1. Open Investments screen.

**Expected Result:**
- Instruments tab shows an empty state message/icon.
- Records tab also shows empty state.
- KPI tiles show Rp 0.
- No crash.

---

## Total Test Cases: 15
| Priority | Count |
|---|---|
| High | 8 |
| Medium | 5 |
| Low | 1 |
| Edge Case | 1 (also Medium) |
