//INTACC01 JOB (MFG,NIGHT),'NIGHTLY INTEREST',
//             CLASS=A,MSGCLASS=X,MSGLEVEL=(1,1),
//             NOTIFY=&SYSUID
//*
//* SAMPLE JCL ONLY — not executed in CI, not a real bank's proc.
//* Nightly savings interest accrual for fictional Meridian Financial Group.
//*
//STEP01   EXEC PGM=INTACC01
//STEPLIB  DD DSN=MFG.COBOL.LOADLIB,DISP=SHR
//ACCTMAST DD DSN=MFG.DEPOSIT.ACCTMAST,DISP=SHR
//INTTRAN  DD DSN=MFG.DEPOSIT.INTTRAN(+1),
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(1,1),RLSE),
//             DCB=(RECFM=FB,LRECL=80,BLKSIZE=0)
//SYSOUT   DD SYSOUT=*
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
20240229
/*
