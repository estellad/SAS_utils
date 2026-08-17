/* Adapted from SAS_utils.sas — the "%flag_genes" section ("SAS loop
   through vars with same prefix"), reusing the same &gene_list. of
   kras/pdl1/clb/nras/naf/tet2/smcla/asxl1/runx1. The macro was defined
   as %flag_genes but invoked as %flag_mutations (never defined) at the
   bottom of the file, so the call could never resolve; also there was
   no tobe_flagged dataset for the embedded DATA step to SET. Fixed the
   macro-name mismatch and added a small mock tobe_flagged dataset with
   the *fl character flags the %scan()-generated code reads, keeping
   the generated fl_&gene./fl_&gene._miss logic exactly as written. */

%let gene_list = kras pdl1 clb nras naf tet2 smcla asxl1 runx1;

data tobe_flagged;
    length krasfl $1 pdl1fl $1 clbfl $1 nrasfl $1 naffl $1 tet2fl $1 smclafl $1 asxl1fl $1 runx1fl $1;
    krasfl="Y"; pdl1fl="N"; clbfl="";  nrasfl="Y"; naffl="N"; tet2fl="Y"; smclafl="";  asxl1fl="N"; runx1fl="Y"; output;
    krasfl="N"; pdl1fl="Y"; clbfl="Y"; nrasfl="";  naffl="Y"; tet2fl="N"; smclafl="Y"; asxl1fl="Y"; runx1fl="N"; output;
    krasfl="Y"; pdl1fl="";  clbfl="N"; nrasfl="Y"; naffl="Y"; tet2fl="N"; smclafl="N"; asxl1fl="";  runx1fl="Y"; output;
run;

/* One thing I really don't understand is SAS function takes variable directly from global environment! */
%macro flag_genes;
data finished_flagging;
    set tobe_flagged;
    %do i=1 %to %sysfunc(countw(&gene_list.));
        %let _gene_var = %scan(&gene_list., &i.);

        fl_&_gene_var. = (&_gene_var.fl = "Y");
        fl_&_gene_var._miss = (&_gene_var.fl = "");
    %end;

    fl_tot_n = (fl_kras_miss = 0 and fl_kras_miss = 0 and fl_kras_miss = 0);
    fl_tot_miss = (fl_kras_miss = 1 or fl_kras_miss = 1 or fl_kras_miss = 1);

    keep fl_: ;
run;
%mend flag_genes;

%flag_genes;

proc print data = finished_flagging;
run;
