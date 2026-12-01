# INTACC01 characterization (verified on GnuCOBOL 3.x)

This document describes what the sample batch job does, how records are laid out, and the seeded leap-year divisor defect as observed by running `make test` and the program directly. **Meridian Financial Group is fictional; all data is synthetic.**

## Job purpose

`INTACC01` is the nightly savings interest-accrual batch for the sample repository. It:

1. Reads **RUN-DATE** from SYSIN as `PIC 9(8)` (`YYYYMMDD`).
2. Opens **ACCTMAST** (account master) and **INTTRAN** (interest transactions) as line-sequential files.
3. Reads every account master record. For rows where `ACCT-TYPE = 'S'`, it computes one day’s interest and writes an **INTTRAN** row. Non-savings accounts are counted as skipped (fixture account `00000004` is type `C`).
4. Prints a short summary (`INTACC01 COMPLETE`, run date, `DAYS-IN-YEAR`, read/posted/skipped counts) and exits.

On the Linux harness, `tests/run-job.sh` maps `ACCTMAST` / `INTTRAN` to a temp directory; JCL in `cobol/jcl/INTACC01.jcl` is illustrative z/OS only and is not executed in CI.

### Verified run (pre-fix, `RUN-DATE=20240229`)

Console output from a local GnuCOBOL run against `tests/fixtures/accounts.dat`:

```
INTACC01 COMPLETE
RUN-DATE 20240229
DAYS-IN-YEAR 365
READ 0000004
POSTED 0000003
SKIPPED 0000001
```

`cobol/logs/INTACC01-20240228.listing` is a synthetic prior-night listing (run date 20240228, still `DAYS-IN-YEAR 365`), not a live operations log.

## Record layouts (80-byte fixed records)

### ACCTMAST (`cobol/copybooks/ACCTMAST.cpy`)

| Field        | Picture      | Meaning                          |
|-------------|--------------|----------------------------------|
| ACCT-ID     | 9(8)         | Account number                   |
| ACCT-TYPE   | X            | `S` = savings (88 level `ACCT-IS-SAVINGS`) |
| ACCT-BALANCE| 9(11)V99     | Balance (implied decimals)       |
| ACCT-APR    | 9(3)V9(2)    | Annual rate percent              |
| FILLER      | X(53)        | Padding                          |

Fixture lines (trailing spaces stripped in tests):

- `00000001` — savings, 10,000.00 @ 18.25%
- `00000002` — savings, 1,000,000.00 @ 5.00%
- `00000003` — savings, 2,500.00 @ 3.65%
- `00000004` — checking (`C`), skipped

### INTTRAN (`cobol/copybooks/INTTRAN.cpy`)

| Field         | Picture  | Meaning                                      |
|--------------|----------|----------------------------------------------|
| INT-ACCT-ID  | 9(8)     | Account                                      |
| INT-RUN-DATE | 9(8)     | Accrual date from SYSIN                     |
| INT-DAYS-YEAR| 9(3)     | Divisor used in the daily rate calculation   |
| INT-AMOUNT   | 9(9)V99  | Daily interest, rounded                      |
| FILLER       | X(50)    | Padding                                      |

Interest formula in `ACCRUE-INTEREST`:

```
WS-INTEREST ROUNDED = (ACCT-BALANCE * ACCT-APR) / 100 / WS-DAYS-IN-YEAR
```

## Leap-year divisor (historical defect, verified)

On `main` before the fix, `SET-DAYS-IN-YEAR` always set `WS-DAYS-IN-YEAR` to **365**, including leap-year run dates (see `DEFECT.md`). That behavior was locked in `tests/expected/leap-year-current.txt`.

With `RUN-DATE=20240229`, a pre-fix run produced:

```
000000012024022936500000000500
000000022024022936500000013699
000000032024022936500000000025
```

That is **365** in the days field and amounts 5.00, 136.99, and 0.25. A 366-day divisor for the same fixture and date yields 4.99, 136.61, and 0.25 (account 3 unchanged at two decimals); see `tests/expected/README.md`.

After the fix, `SET-DAYS-IN-YEAR` sets **366** when the run-date’s calendar year is a leap year (divisible by 400, or by 4 but not by 100). `make test` compares the leap run to `tests/expected/leap-year-correct.txt` (366 in the days field; amounts 4.99, 136.61, 0.25).

The non-leap control (`RUN-DATE=20250228`) still uses 365; `tests/expected/nonleap-current.txt` is unchanged (5.00, 136.99, 0.25 with run date 20250228).

`vb6/RateHelper.bas` mirrors the defect in `DaysInYear()` but is not built or tested in this harness.