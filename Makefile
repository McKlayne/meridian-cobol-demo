# GnuCOBOL 3.x characterization harness for INTACC01.
# Sample repository — not a real bank build.

COBC     ?= cobc
COBFLAGS ?= -std=default -Wall -fixed -I cobol/copybooks
BIN      := bin/INTACC01
SRC      := cobol/src/INTACC01.cbl
FIXTURE  := tests/fixtures/accounts.dat

.PHONY: all test clean characterize

all: $(BIN)

$(BIN): $(SRC) cobol/copybooks/ACCTMAST.cpy cobol/copybooks/INTTRAN.cpy
	mkdir -p bin
	$(COBC) $(COBFLAGS) -x -o $(BIN) $(SRC)

# RUN-DATE is passed on stdin (SYSIN).
# COB_FILE maps the ASSIGN names to paths.
define run-job
	rm -f $(3)
	printf '%s\n' $(2) | \
	  COB_FILE_PATH="$(CURDIR)" \
	  COB_FILE_ACCTMAST="$(CURDIR)/$(FIXTURE)" \
	  COB_FILE_INTTRAN="$(CURDIR)/$(3)" \
	  $(1)
endef

# GnuCOBOL ASSIGN TO "ACCTMAST" is resolved via the environment
# variable of the same name when using the default file mapping,
# or via a wrapper script. tests/run-job.sh handles this portably.

test: $(BIN)
	@tests/run-job.sh $(BIN) 20240229 tests/out-leap.dat
	@tests/run-job.sh $(BIN) 20250228 tests/out-nonleap.dat
	@diff -u tests/expected/leap-year-correct.txt tests/out-leap.dat
	@diff -u tests/expected/nonleap-current.txt tests/out-nonleap.dat
	@echo "CHARACTERIZATION TESTS PASSED"

# Rebuild gold files from the current (possibly buggy) program.
# Used only when intentionally refreshing the locked baseline.
characterize: $(BIN)
	@tests/run-job.sh $(BIN) 20240229 tests/expected/leap-year-correct.txt
	@tests/run-job.sh $(BIN) 20250228 tests/expected/nonleap-current.txt
	@echo "Gold files rewritten from current program output."

clean:
	rm -rf bin tests/out-leap.dat tests/out-nonleap.dat
