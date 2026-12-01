      *****************************************************************
      * INTTRAN — daily interest posting record written by INTACC01.
      * Fixed 80-byte record. Sample layout only.
      *****************************************************************
       01  INTEREST-TRAN-REC.
           05  INT-ACCT-ID         PIC 9(8).
           05  INT-RUN-DATE        PIC 9(8).
           05  INT-DAYS-YEAR       PIC 9(3).
           05  INT-AMOUNT          PIC 9(9)V99.
           05  FILLER              PIC X(50).
