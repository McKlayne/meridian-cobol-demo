      *****************************************************************
      * ACCTMAST — savings / deposit account master (sample layout).
      * Fixed 80-byte record. Amounts are implied-decimal, not edited.
      * Not a real bank file format.
      *****************************************************************
       01  ACCOUNT-MASTER-REC.
           05  ACCT-ID             PIC 9(8).
           05  ACCT-TYPE           PIC X.
               88  ACCT-IS-SAVINGS VALUE 'S'.
           05  ACCT-BALANCE        PIC 9(11)V99.
           05  ACCT-APR            PIC 9(3)V9(2).
           05  FILLER              PIC X(53).
