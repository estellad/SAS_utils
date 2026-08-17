/* Adapted from SAS_utils.sas — the %export macro (top of the file).
   The original used curly "smart quotes" (copy-pasted from a word
   processor) around every string literal and OUTFILE path, which SAS
   cannot parse as string delimiters, and had an unterminated %if with
   no %end/PROC EXPORT close. Straightened the quotes, closed out the
   macro body, and pointed OUTFILE at a relative path so the same
   %export(dataset=, name=, sheet=, type=) call from the repo runs
   end-to-end against a small mock dataset. */

%macro export(dataset, name, sheet, type);
    PROC EXPORT DATA = &dataset.
        OUTFILE = "./output/&name..&type."
        DBMS = &type. REPLACE;
    RUN;
%mend export;

data something;
    input id product $ amount;
    datalines;
1 widget 10.50
2 gadget 22.00
3 gizmo 7.25
4 widget 15.75
5 gadget 30.00
;
run;

%export(dataset = something, name = Something, sheet = tabA, type = csv);

proc print data = something;
run;
