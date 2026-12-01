# Seeded defect — INTACC01 leap-year divisor

**Status:** fixed in COBOL (`SET-DAYS-IN-YEAR`); regression locked in `tests/expected/leap-year-correct.txt`.
**This is an intentional teaching defect** in a sample repository, not a finding about a real bank.

## Symptom

`INTACC01` computes daily interest as:

```
BALANCE * APR / 100 / DAYS-IN-YEAR
```

`DAYS-IN-YEAR` is hardcoded to `365` for every run date, including leap-year dates. On 29 February, and on any other day in a leap year, accrued interest is slightly overstated relative to an actual/actual day count.

## How to see it

The characterization tests in `tests/` run the job with `RUN-DATE=20240229` (a leap day) against `tests/fixtures/accounts.dat`. The gold file `tests/expected/leap-year-current.txt` locks the **current, incorrect** 365-day amounts. A correct 366-day result would differ in the second decimal for the seeded accounts (see comments in that file).

A non-leap control run (`RUN-DATE=20250228`) is also locked. That path is already correct, because 2025 is not a leap year.

## Related VB6 module

`vb6/RateHelper.bas` exposes `DaysInYear()` which also returns 365 unconditionally. It is included as estate context. It is not compiled in CI (VB6 is not available on the Linux runner).

## What a fix should do

Use 366 as the divisor when the run-date year is a leap year (year divisible by 400, or divisible by 4 but not by 100). Add a regression test that the leap-year output matches the 366-day amounts. Leave the non-leap control run unchanged.

## Locked current amounts (20240229, 365-day divisor)

| Account | Balance | APR | Current (365) | Correct (366) |
|---------|---------|-----|----------------|----------------|
| 00000001 | 10,000.00 | 18.25% | 5.00 | 4.99 |
| 00000002 | 1,000,000.00 | 5.00% | 136.99 | 136.61 |
| 00000003 | 2,500.00 | 3.65% | 0.25 | 0.25 (unchanged at two decimals) |

Checking account 00000004 is skipped.
