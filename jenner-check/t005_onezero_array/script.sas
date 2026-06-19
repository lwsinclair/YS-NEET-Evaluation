/* Bundle derived from STAND_macro_new.sas: the %missing_array and           */
/* %onezero_array macros. These operate on the monthly indicator vectors     */
/* the pipeline builds (var_start through var_end): %missing_array fills      */
/* missing months with zero, and %onezero_array additionally collapses any   */
/* non-zero month to a 1 (a presence indicator). Both definitions are taken  */
/* verbatim from the repo; mock 6-month earnings and benefit vectors run     */
/* through each macro.                                                        */

%macro missing_array(var,start,end);
array &var._(*) &var._&start.-&var._&end.;
do ind=&start. to &end.;
i=ind-(&start.-1);
			if &var._(i)=. then &var._(i)=0;
drop i ind;
end;
%mend;

%macro onezero_array(var,start,end);
array &var._(*) &var._&start.-&var._&end.;
do ind=&start. to &end.;
i=ind-(&start.-1);
			if &var._(i)=. then &var._(i)=0;
			if &var._(i) not in (0,.) then &var._(i)=1;
drop i ind;
end;
%mend;

/* Mock monthly vectors for three people: earn_1..earn_6 (dollar amounts,    */
/* some months missing) and ben_1..ben_6 (benefit dollars, some missing).    */
data activity;
	infile datalines dsd truncover;
	input snz_uid
	      earn_1 earn_2 earn_3 earn_4 earn_5 earn_6
	      ben_1 ben_2 ben_3 ben_4 ben_5 ben_6;
datalines;
1,1200,1200,.,.,1350,1350,.,.,420,420,.,.
2,.,.,.,.,.,.,310,310,310,310,310,310
3,800,.,950,.,.,1100,.,.,.,.,.,.
;
run;

/* %missing_array: fill missing earnings months with zero (keep dollar       */
/*                 amounts intact).                                          */
/* %onezero_array: turn the benefit vector into a 0/1 receipt indicator.     */
data indicators;
	set activity;
	%missing_array(earn,1,6);
	%onezero_array(ben,1,6);
run;

proc print data=indicators noobs;
	var snz_uid earn_1-earn_6 ben_1-ben_6;
	title "Monthly earnings (missing -> 0) and benefit receipt indicators (0/1)";
run;
