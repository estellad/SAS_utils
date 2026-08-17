/* Adapted from SAS_utils.sas — the "%count_days" section ("SAS loop
   through vars with diff indexing - fix"), which builds an indexed
   %do loop reading a_day&i._num / a_day&i._cat and writing count_&i.
   plus a look-ahead count_&j._new via %let j = %eval(i+1). The macro
   body was never wrapped in a DATA step in the original, so it had no
   input to run against; the %do used a bare "to" instead of the
   documented "%to" keyword, and the look-ahead used a bare %eval(i+1)
   instead of %eval(&i.+1) (a macro variable reference must have the
   leading & to resolve inside %eval). Built the mock a_day1_num..
   a_day21_num / a_day1_cat..a_day20_cat inputs with an explicit
   %do/%to generator (day 21 supplied so the i=20 look-ahead to day21
   resolves cleanly), keeping the same look-ahead-by-one logic. */

%macro make_daily_obs;
data daily_obs;
    %do i = 1 %to 21;
        a_day&i._num = mod(&i.*7, 13);
    %end;
    %do i = 1 %to 20;
        a_day&i._cat = ifc(mod(&i.,3)=0, "A", "B");
    %end;
run;
%mend make_daily_obs;
%make_daily_obs;

%macro count_days;
    %do i = 1 %to 20;
    /* Note this is not a double loop */
    %let j = %eval(&i.+1);
    if a_day&i._num > 0 and a_day&i._cat = "A" then do;
        count_&i. = a_day&i._num;
        count_&j._new = a_day&j._num;
    end;
    %end;
%mend count_days;

data flagged_days;
    set daily_obs;
    %count_days;
run;

proc print data = flagged_days;
run;
