/* Adapted from SAS_utils.sas — the "Batch CONVERT Character to Dates"
   section (%chartodate + the &vars macro variable list of date columns:
   birth_date death_date graduate_date marry_date vacation_date).
   The original macro generated format/if/drop/rename statements but was
   never actually wrapped in a DATA step, so it had nowhere to run; the
   %let vars line was also missing its trailing semicolon. Kept the same
   variable list and the same vtype()-driven char-vs-numeric branch, and
   wrapped the generated code in a DATA step against a small mock dataset
   with a mix of character and already-numeric date columns. */

%let vars = birth_date death_date graduate_date marry_date vacation_date;

data raw_dates;
    length birth_date $10 death_date $10 marry_date $10 vacation_date $10;
    graduate_date = '15JUN2012'd;
    format graduate_date yymmdd10.;
    birth_date = '01/15/1990'; death_date = '';           marry_date = '06/20/2015'; vacation_date = '07/04/2023'; output;
    birth_date = '03/22/1985'; death_date = '11/02/2020'; marry_date = '';           vacation_date = '12/25/2022'; output;
    birth_date = '09/09/1978'; death_date = '';           marry_date = '05/01/2010'; vacation_date = '08/15/2021'; output;
run;

%macro chartodate;
    %do i=1 %to %sysfunc(countw(&vars.));
        %let var = %scan(&vars., &i.);
        format &var._ MMDDYY10.;
        if vtype(&var.) = 'N' then &var._ = &var.;
        if vtype(&var.) = 'C' then &var._ = input(&var., MMDDYY10.);

        drop &var.;
        rename &var._ = &var.;
    %end;
%mend chartodate;

data converted_dates;
    set raw_dates;
    %chartodate;
run;

proc print data = converted_dates;
run;
