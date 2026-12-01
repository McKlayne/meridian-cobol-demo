       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTACC01.
       AUTHOR. SAMPLE-REPO NOT A REAL BANK.
      *****************************************************************
      * INTACC01 — Nightly savings interest accrual.
      *
      * Sample job for a fictional bank. Synthetic data only.
      * Reads ACCOUNT-MASTER, writes INTEREST-TRAN for savings accounts.
      * SYSIN card 1: RUN-DATE as YYYYMMDD.
      *
      * DAYS-IN-YEAR is 366 for leap-year run dates (see DEFECT.md history).
      *****************************************************************
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ACCT-MASTER-FILE ASSIGN TO "ACCTMAST"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT INTEREST-FILE ASSIGN TO "INTTRAN"
               ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  ACCT-MASTER-FILE.
       COPY "ACCTMAST.cpy".
       FD  INTEREST-FILE.
       COPY "INTTRAN.cpy".

       WORKING-STORAGE SECTION.
       01  WS-RUN-DATE             PIC 9(8).
       01  WS-RUN-DATE-X           REDEFINES WS-RUN-DATE.
           05  WS-RUN-YEAR         PIC 9(4).
           05  WS-RUN-MONTH        PIC 9(2).
           05  WS-RUN-DAY          PIC 9(2).
       01  WS-DAYS-IN-YEAR         PIC 9(3).
       01  WS-LEAP-WORK.
           05  WS-REM400           PIC 9(4).
           05  WS-REM100           PIC 9(4).
           05  WS-REM4             PIC 9(4).
           05  WS-LEAP-QUOT        PIC 9(4).
       01  WS-INTEREST             PIC 9(9)V99.
       01  WS-EOF-ACCT             PIC X VALUE 'N'.
           88  ACCT-EOF            VALUE 'Y'.
       01  WS-COUNTS.
           05  WS-READ-COUNT       PIC 9(7) VALUE 0.
           05  WS-POST-COUNT       PIC 9(7) VALUE 0.
           05  WS-SKIP-COUNT       PIC 9(7) VALUE 0.

       PROCEDURE DIVISION.
       MAIN-PROCEDURE.
           ACCEPT WS-RUN-DATE FROM SYSIN
           IF WS-RUN-DATE IS NOT NUMERIC
              OR WS-RUN-DATE = 0
              DISPLAY "INTACC01: invalid or missing RUN-DATE on SYSIN"
              MOVE 12 TO RETURN-CODE
              STOP RUN
           END-IF
           PERFORM SET-DAYS-IN-YEAR
           OPEN INPUT ACCT-MASTER-FILE
           OPEN OUTPUT INTEREST-FILE
           PERFORM UNTIL ACCT-EOF
              READ ACCT-MASTER-FILE
                 AT END
                    SET ACCT-EOF TO TRUE
                 NOT AT END
                    ADD 1 TO WS-READ-COUNT
                    PERFORM PROCESS-ACCOUNT
              END-READ
           END-PERFORM
           CLOSE ACCT-MASTER-FILE
           CLOSE INTEREST-FILE
           DISPLAY "INTACC01 COMPLETE"
           DISPLAY "RUN-DATE " WS-RUN-DATE
           DISPLAY "DAYS-IN-YEAR " WS-DAYS-IN-YEAR
           DISPLAY "READ " WS-READ-COUNT
           DISPLAY "POSTED " WS-POST-COUNT
           DISPLAY "SKIPPED " WS-SKIP-COUNT
           STOP RUN.

       SET-DAYS-IN-YEAR.
           MOVE 365 TO WS-DAYS-IN-YEAR
           DIVIDE WS-RUN-YEAR BY 400
              GIVING WS-LEAP-QUOT REMAINDER WS-REM400
           IF WS-REM400 = 0
              MOVE 366 TO WS-DAYS-IN-YEAR
           ELSE
              DIVIDE WS-RUN-YEAR BY 100
                 GIVING WS-LEAP-QUOT REMAINDER WS-REM100
              IF WS-REM100 NOT = 0
                 DIVIDE WS-RUN-YEAR BY 4
                    GIVING WS-LEAP-QUOT REMAINDER WS-REM4
                 IF WS-REM4 = 0
                    MOVE 366 TO WS-DAYS-IN-YEAR
                 END-IF
              END-IF
           END-IF
           .

       PROCESS-ACCOUNT.
           IF ACCT-IS-SAVINGS
              PERFORM ACCRUE-INTEREST
              PERFORM WRITE-INTEREST-TRAN
              ADD 1 TO WS-POST-COUNT
           ELSE
              ADD 1 TO WS-SKIP-COUNT
           END-IF
           .

       ACCRUE-INTEREST.
           COMPUTE WS-INTEREST ROUNDED =
              (ACCT-BALANCE * ACCT-APR) / 100 / WS-DAYS-IN-YEAR
           .

       WRITE-INTEREST-TRAN.
           MOVE SPACES TO INTEREST-TRAN-REC
           MOVE ACCT-ID TO INT-ACCT-ID
           MOVE WS-RUN-DATE TO INT-RUN-DATE
           MOVE WS-DAYS-IN-YEAR TO INT-DAYS-YEAR
           MOVE WS-INTEREST TO INT-AMOUNT
           WRITE INTEREST-TRAN-REC
           .
