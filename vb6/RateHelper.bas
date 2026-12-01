Attribute VB_Name = "RateHelper"
Option Explicit

' Sample VB6 helper from fictional branch / agency tooling.
' Not Meridian Financial Group production code. Not compiled in CI.
'
' Related seeded defect: DaysInYear always returns 365, including
' in leap years. See ../DEFECT.md.

Public Function DaysInYear(ByVal asOf As Date) As Integer
    ' SEEDED DEFECT: ignores leap years.
    DaysInYear = 365
End Function

Public Function DailyInterest(ByVal balance As Currency, ByVal aprPct As Double, ByVal asOf As Date) As Currency
    DailyInterest = CCur((balance * aprPct / 100) / DaysInYear(asOf))
End Function
