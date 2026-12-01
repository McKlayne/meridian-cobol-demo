#!/usr/bin/env bash
# Run INTACC01 against the fixture file. Portable GnuCOBOL file mapping.
# Usage: tests/run-job.sh BIN RUN-DATE OUTFILE
set -euo pipefail
BIN=$1
RUN_DATE=$2
OUT=$3
ROOT=$(cd "$(dirname "$0")/.." && pwd)
FIX="$ROOT/tests/fixtures/accounts.dat"
WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT
cp "$FIX" "$WORKDIR/ACCTMAST"
# ASSIGN TO "ACCTMAST" / "INTTRAN" resolves to those filenames in cwd.
(
  cd "$WORKDIR"
  printf '%s\n' "$RUN_DATE" | "$ROOT/$BIN"
)
# Normalize: drop trailing spaces so diffs stay stable.
if [[ -f "$WORKDIR/INTTRAN" ]]; then
  sed -E 's/[[:space:]]+$//' "$WORKDIR/INTTRAN" > "$OUT"
else
  echo "INTACC01 produced no INTTRAN file" >&2
  exit 1
fi
