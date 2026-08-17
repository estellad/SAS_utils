/* Adapted from SAS_utils.sas — the final "SAS for-loop for vars"
   section: an ARRAY over var_high/short_var/tomorrow/still/not/holiday
   with a DO OVER that zeroes out anything not equal to 1. The original
   was a bare array + do-over with no DATA step and no source variables
   to array-ize, so it had nothing to compile against. Wrapped the same
   ARRAY/DO OVER statements in a DATA step over a small mock dataset
   with those exact six variable names as 0/1 flags. */

data flags_raw;
    input var_high short_var tomorrow still not holiday;
    datalines;
1 0 1 1 0 1
0 1 1 0 0 0
1 1 0 1 1 1
2 0 1 0 1 0
;
run;

data flags_clean;
    set flags_raw;
    array somevars var_high short_var tomorrow still not holiday;
    do over somevars;
        if somevars ^= 1 then somevars = 0;
    end;
run;

proc print data = flags_clean;
run;
