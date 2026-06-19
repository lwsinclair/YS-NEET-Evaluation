/* Bundle derived from STAND_macro_new.sas: the %overlap_days macro.         */
/* Given two date spells (start1-end1 and start2-end2) it computes the       */
/* number of overlapping days, covering all four overlap geometries          */
/* (spell2 within spell1, spell2 ends after spell1, spell1 within spell2,    */
/* spell1 starts after spell2) and returns 0 when the spells are disjoint.   */
/* The macro is taken verbatim from the repo; a small DATA step runs it      */
/* across one row per geometry plus a disjoint case.                         */

%macro overlap_days(start1,end1,start2,end2,days);

if not ((&end1.<&start2.) or (&start1.>&end2.)) then do;
   if (&start1. <= &start2.) and  (&end1. >= (&end2.)) then &days.=(&end2.-&start2.)+1;
   else if (&start1. <= &start2.) and  (&end1. <= (&end2.)) then &days.=(&end1.-&start2.)+1;
   else if (&start1. >= &start2.) and  (&end1. <= (&end2.)) then &days.=(&end1.-&start1.)+1;
   else if (&start1. >= &start2.) and  (&end1. >= (&end2.)) then &days.=(&end2.-&start1.)+1;
end;
else  &days.=0;
%mend;

/* One row per overlap geometry, all expressed as day numbers for clarity. */
data pairs;
	infile datalines dsd truncover;
	input case :$40. a_start a_end b_start b_end;
datalines;
spell2 fully within spell1,1,100,40,60
spell2 ends after spell1,1,50,30,80
spell1 fully within spell2,40,60,1,100
spell1 starts after spell2,30,80,1,50
spells disjoint,1,20,50,60
;
run;

data overlaps;
	set pairs;
	%overlap_days(a_start,a_end,b_start,b_end,overlap);
run;

proc print data=overlaps noobs;
	var case a_start a_end b_start b_end overlap;
	title "Overlapping days between two spells, by geometry";
run;
