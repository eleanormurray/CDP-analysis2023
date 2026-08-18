/* Adapted from SAS/Program_1a_Data_Cleaning_wide.sas -- the "Demographic &
   Baseline-Only Variables" block (age_bin/age_cat/nonwhite/mi_bin/rbw_bin
   derivation from raw CDP trial fields) plus the immediately following
   "New York Heart Association Risk group" array carry-forward block
   (NIHA1-NIHA6 -> NIHA_bin1-6 -> NIHA_FV0-FV15), both copied verbatim from
   the repo. In the original these run as part of one very large DATA step
   reading cdp.allcdp_new (the restricted-access NIH BioLINCC Coronary Drug
   Project extract, which we do not have and would not ship even if we
   did); here they run as their own DATA step against a small mock dataset
   with the same raw column names (iage, irc, nmi, rbw, NIHA1-NIHA6) the
   original block actually reads, including a couple of missing values and
   the documented NIHA "9 = invalid, recode to missing" sentinel. */

data mock_raw;
   input id iage irc nmi rbw NIHA1-NIHA6;
   datalines;
1 58 1 2 1.20 1 1 2 2 1 1
2 47 2 0 1.05 2 9 2 2 2 2
3 61 3 3 1.30 1 1 1 . 1 1
4 39 1 1 0.95 2 2 2 2 . .
5 52 2 0 1.15 1 1 1 1 1 1
6 66 1 2 1.40 . 2 2 2 2 2
;
run;

data expertdag_demo;
   set mock_raw;

   /***Demographic & Baseline-Only Variables****/
   age_bin = .;
   if iage ge 55 then age_bin = 1;
   else if .< iage <55 then age_bin = 0;

   age_cat = .;
   if .< iage <45 then age_cat =0;
   else if 45 le iage < 50 then age_cat = 1;
   else if 50 le iage < 55 then age_cat = 2;
   else if 55 le iage < 60 then age_cat = 3;
   else if 60 le iage  then age_cat = 4;

   nonwhite = .;
   if irc = 1 then nonwhite = 0;
   else if irc in (2,3) then nonwhite = 1;

   mi_bin = .;
   if NMI ge 2 then mi_bin = 1;
   else if .< NMI <2 then mi_bin = 0;

   rbw_bin = .;
   if RBW ge 1.15 then rbw_bin = 1;
   else if . < RBW < 1.15 then rbw_bin = 0;

   /***Time-varying Covariates*****************/
   /*New York Heart Association Risk group: 1 v 2 at baseline; 1 v (2,3,4) over follow-up*/
   array NIHA_FV(17) NIHA_FV1 - NIHA_FV17;
   array NIHA(6) NIHA1 - NIHA6;
   array NIHA_bin(6) NIHA_bin1 - NIHA_bin6;
   do i = 1 to 6;
   	if NIHA(i) = 1 then NIHA_bin(i) = 0;
   	else if NIHA(i) = 9 then do;
   		NIHA(i) = . ;
   		NIHA_bin(i) = .;
   		end;
   	else if NIHA(i) >1 then NIHA_bin(i) = 1;
   	end;
   NIHA_FV0 = NIHA_bin1;
   NIHA_FV1 = NIHA_bin1;
   NIHA_FV2 = NIHA_bin1;
   do i = 2 to 6;
   	if NIHA_bin(i) ne . then do;
   		NIHA_FV((i-1)*3) = NIHA_bin(i);
   		NIHA_FV((i-1)*3+1) = NIHA_bin(i);
   		NIHA_FV((i-1)*3+2) = NIHA_bin(i);
   		end;
   	else do;
   		NIHA_FV((i-1)*3) = .;
   		NIHA_FV((i-1)*3+1) = .;
   		NIHA_FV((i-1)*3+2) = .;
   		end;
   	end;

   keep id age_cat age_bin nonwhite mi_bin rbw_bin NIHA_FV0-NIHA_FV6 NIHA_bin1;
run;

proc print data=expertdag_demo noobs;
   title "Derived demographic + NIHA-carry-forward covariates";
run;
