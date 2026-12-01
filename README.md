# meridian-cobol-demo

**Sample legacy repository for a fictional bank.**

This is not Meridian Financial Group's code, and Meridian Financial Group is not a real company. The accounts, rates, and run logs in this repository are synthetic. Nothing here is production data, a customer record, or a claim about any real institution.

It exists so a Grok Build (Cursor, rebranded) cloud agent can be shown doing real work on a COBOL batch job: read the job and copybooks, add characterization tests, fix a documented defect, and open a pull request under branch protection. A named human must approve before merge. **Do not merge agent pull requests in this repository as part of the demo.**

## What is in here

- `cobol/src/INTACC01.cbl` — nightly savings interest-accrual batch job
- `cobol/copybooks/` — `ACCTMAST.cpy` (account master) and `INTTRAN.cpy` (interest posting)
- `cobol/jcl/INTACC01.jcl` — illustrative z/OS JCL (not executed in CI)
- `cobol/logs/` — synthetic prior-run listings
- `vb6/RateHelper.bas` — a small VB6 interest helper from fictional branch tooling (not compiled in CI)
- `DEFECT.md` — the seeded, documented defect
- `tests/` — a GnuCOBOL characterization harness that compiles and runs in GitHub Actions

## The job, in brief

`INTACC01` reads a fixed-length account-master file, skips anything that is not a savings account (`ACCT-TYPE = S`), and writes a daily interest transaction. The run date is supplied on SYSIN as `YYYYMMDD`.

## Build and test

Requires [GnuCOBOL](https://gnucobol.sourceforge.io/) 3.x (`cobc`).

```bash
make test
```

CI runs the same target on every pull request (`.github/workflows/ci.yml`).

## Governance

- Default branch: `main`
- Branch protection: pull requests required, one approving review, conversation resolution, no force-push, no deletions
- Named human approver: the repository owner, **McKlayne Marshall** (`@McKlayne`), via `CODEOWNERS`
- Agents may open pull requests. They may not merge them.
