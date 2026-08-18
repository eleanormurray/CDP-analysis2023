/* Adapted from SAS/Program3.sas's %partB_unadjusted macro (definition
   below, unmodified) -- the unadjusted crude risk-difference tabulation
   from "New Analyses: Baseline Covariates Only" (adherence carried
   forward across up to 2 missed visits). The real input is the placebo
   arm of the NIH BioLINCC Coronary Drug Project trial (restricted
   access); this bundle substitutes a small mock dataset with the same
   two columns the macro actually reads -- adhx15bin (adherence <80% vs
   >=80%) and dth5 (5-year mortality) -- with a libname pointed at a
   local scratch folder instead of the original Windows path, and
   proc printto suppressed to keep the log clean since Jenner writes
   the listing directly to output. */

libname cdp "%sysfunc(pathname(work))";

data cdp.expertdag_wide2;
   input id adhx15bin dth5;
   datalines;
1 0 0
2 0 0
3 0 1
4 1 0
5 1 1
6 1 1
7 0 0
8 1 0
9 0 1
10 1 1
11 0 0
12 1 1
13 0 0
14 1 0
15 0 1
16 1 1
17 0 0
18 1 0
19 0 0
20 1 1
;
run;

/* %partB_unadjusted, verbatim from SAS/Program3.sas (proc printto redirect
   dropped -- Jenner returns the listing directly). */
%macro partB_unadjusted(inset = , titlemain = , nboot=, lib=);
%let rawdata = &lib..&inset;

/******a. Unadjusted*********************/
title &titlemain;

/*Tabulate Unadjusted Probabilities*/

proc freq data = &rawdata;

	tables adhx15bin*dth5 / nopercent nocol cl binomial riskdiff;
run;

%mend partB_unadjusted;

%partB_unadjusted(inset = ExpertDAG_wide2, titlemain = "Unadjusted, Missed Adherence Carried Forward",
	nboot = 500, lib = cdp);
