/* Adapted from SAS_utils.sas — the %dropmissing macro ("DROP Columns
   With All Missing"). The original had a malformed parameter list
   (%macro dropmissing(in data, outdate) — a stray space split "indata"
   into two params, and "outdate" didn't match the "&outdata." used in
   the body), "proc content" instead of "proc contents", curly quotes
   in both PROC SQL SEPARATED BY clauses, and "output out=maxout(drop_:)"
   which isn't valid PROC MEANS OUTPUT syntax. Fixed the parameter
   names, the PROC name, the quoting, and the OUTPUT statement (drop the
   *_FREQ_/*_TYPE_ helper vars explicitly instead), keeping the same
   contents -> means -> transpose -> sql -> data-step-drop pipeline the
   macro was clearly going for, and ran it against a small mock dataset
   with one all-missing numeric column. */

data dataset_messy;
    input id score1 score2 score3;
    datalines;
1 85 . 90
2 78 . 88
3 92 . 95
4 60 . 70
;
run;

%macro dropmissing(indata, outdata);
    proc contents data = &indata. noprint out=cont;
    run;

    proc sql noprint;
        select name into :namelist separated by " " from cont where type=1;
    quit;

    proc means noprint data=&indata.;
        var &namelist.;
        output out=maxout(drop=_type_ _freq_) max=;
    run;

    proc transpose data=maxout out=max_col;
    run;

    proc sql noprint;
        select distinct _name_ into :del separated by " " from max_col where col1=.;
    quit;

    data &outdata.;
        set &indata. (drop = &del.);
    run;
%mend dropmissing;

%dropmissing(dataset_messy, dataset_useful);

proc print data = dataset_useful;
run;
