# Locked characterization output

`leap-year-current.txt` and `nonleap-current.txt` are the **current** program output, including the 365-day leap-year defect. `make test` compares against these files.

A correct leap-year (366-day) result for the same fixture, `RUN-DATE=20240229`, would be:

```
000000012024022936600000000499
000000022024022936600000013661
000000032024022936600000000025
```

That is 4.99, 136.61, and 0.25. Account 00000003 does not change at two-decimal rounding. These amounts are not yet locked as a regression file; a fix should add that file and a test.
