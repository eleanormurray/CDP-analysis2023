/* Adapted from SAS/Program_1a2_DropMissing.sas's %drop_missing macro
   (definition below, unmodified) plus a small mock ExpertDAG-shaped
   dataset standing in for cdp.ExpertDAG -- the real input comes from the
   restricted-access NIH BioLINCC Coronary Drug Project extract, which we
   do not have and would not ship even if we did. The mock data uses the
   same column names/roles (ID plus a short covariate list) with a few
   deliberately missing values so the macro's exclusion logic is exercised
   for real. */

data work.mock_expertdag;
   input ID age_bin mi_bin nonwhite;
   datalines;
101 1 0 0
102 0 1 1
103 1 . 0
104 0 0 1
105 . 1 0
106 1 1 1
107 0 0 0
108 1 . 1
109 0 1 0
110 1 0 1
;
run;

%let covs_demo = age_bin mi_bin nonwhite;

/* %drop_missing, verbatim from SAS/Program_1a2_DropMissing.sas */
%macro drop_missing(covs, data_in = , data_out = );
proc freq data = &data_in nlevels;
tables ID /noprint;
title 'Before exclusion of missing baseline vars';
run;

data missing;
	set &data_in;
	if nmiss(of %sysfunc(tranwrd(%sysfunc(compbl(&covs)),%str( ), %str(,))) ) then output;
run;

data &data_out;
	set &data_in;
	if nmiss(of %sysfunc(tranwrd(%sysfunc(compbl(&covs)),%str( ), %str(,))) ) then delete;
run;

proc freq data = &data_out nlevels;
tables ID /noprint;
title 'After exclusion of missing baseline vars';
run;

proc freq data = missing nlevels;
tables ID /noprint;
title 'Deleted observations';
run;
%mend drop_missing;

%drop_missing(&covs_demo, data_in = work.mock_expertdag, data_out = work.mock_expertdag_clean);

proc print data=work.mock_expertdag_clean noobs;
   title 'Rows remaining after drop_missing (expect 7 of 10)';
run;
