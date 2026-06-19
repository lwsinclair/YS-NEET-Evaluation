/* Bundle derived from the %OVERLAP macro in STAND_macro_new.sas.            */
/* %OVERLAP removes overlaps in spell coverage: it keeps the earlier spell   */
/* and pushes out the start of any subsequent overlapping spell, sending     */
/* fully-covered spells to a "deletes" dataset. The macro definition below   */
/* is taken verbatim from STAND_macro_new.sas; a small set of mock spell     */
/* records exercises every branch (disjoint, fully covered, partial          */
/* overlap).                                                                  */

%macro OVERLAP (dataset,examine= F );
%* 	This macro removes overlaps in spell coverage.
	The base code for the macro was written by Sylvia.
	The operating principle is to keep the information in the earlier spell (assuming it is correct)
	and then adjust the dates of the subsequent spell/s by pushing them out.
	;

proc sort data= &dataset ;
	by snz_uid startdate enddate;
	run ;

data 	&dataset._OR ( drop =  tempstart tempend startdate enddate delete_flag  rename=(newstart=startdate newend=enddate))
		deletes (drop= delete_flag)
		%if &examine = T %then examine ;
		;
	length delete_flag 3 ;
	set &dataset;
	by snz_uid startdate enddate;
	retain tempstart tempend ;
	format tempstart tempend newstart newend date9.;

	%* checking ;
	if startdate = .  or enddate = . or enddate < startdate then abort ;

	delete_flag = 0 ;
	if first.snz_uid then do;
    	tempstart=startdate;
    	tempend=enddate;
    	newstart=startdate;
    	newend=enddate;
    	end;
	if not first.snz_uid then do;
    	if enddate<=tempend then do;
       		newstart=.;
       		newend=.;
			delete_flag = 1 ;
       		end;
    	else if startdate<=tempend and enddate>tempend then do;
        	newstart=tempend+1;
        	newend=enddate;
        	tempstart=newstart;
        	tempend=newend;
        	end;
    	else if startdate>tempend then do;
        	newstart=startdate;
        	newend=enddate;
        	tempstart=newstart;
        	tempend=newend;
        	end;
		else abort ;
   	end;

	* Output ;
	if 	delete_flag = 0 	then	output &dataset._OR ;
	else if delete_flag = 1 then 	output deletes ;
	%if &examine = T %then output examine ; ;

run;
%mend;

/* Mock spell data: three people with a mix of disjoint, contained and       */
/* partially-overlapping spells.                                             */
data spells;
	infile datalines dsd truncover;
	input snz_uid startdate :date9. enddate :date9.;
	format startdate enddate date9.;
datalines;
1,01JAN2015,31MAR2015
1,01FEB2015,30APR2015
1,01JUN2015,30JUN2015
2,01JAN2016,30JUN2016
2,01MAR2016,30APR2016
3,01JAN2017,31JAN2017
3,01FEB2017,28FEB2017
;
run;

%OVERLAP(spells);

proc print data=deletes;
	title "Spells deleted as fully covered by an earlier spell";
run;

proc sql;
	title "Spell counts before and after overlap removal, by person";
	select a.snz_uid,
	       count(distinct a.startdate) as spells_in,
	       (select count(*) from spells_OR b where b.snz_uid = a.snz_uid) as spells_out
	from spells a
	group by a.snz_uid
	order by a.snz_uid;
quit;
