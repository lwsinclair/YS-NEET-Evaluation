/* Bundle derived from STAND_macro_new.sas: the %aggregate_by_month macro    */
/* and the %spells_days_calc helper it calls. Together they spread each       */
/* benefit/earnings spell across the calendar months it touches and report   */
/* the number of in-window days per month (optionally a daily dollar         */
/* amount, here gross_daily_amt). Both macro definitions are taken verbatim   */
/* from the repo; a few mock spells exercise the month-by-month accrual.      */

%macro spells_days_calc(startdate,enddate,start_window,end_window,fileout,gross_daily_amt) ;

	* if inside the window ;
	if (&startdate <= &end_window   and &enddate >= &start_window ) then do;
		* calculate the spell days based on the various start and end dates and the appropriate window ;
		if &startdate <= &start_window and  (&enddate < &end_window)     then days = &enddate    - &start_window +1 ;
		if &startdate <= &start_window and  (&end_window  <= &enddate )  then days = &end_window - &start_window +1 ;
		if (&start_window < &startdate ) 	and  (&enddate < &end_window)  then days = &enddate    - &startdate +1 ;
		if (&start_window < &startdate ) 	and  (&end_window <=	&enddate) then days = &end_window - &startdate +1 ;
		%if &gross_daily_amt ne     %then gross_earnings_amt = days * &gross_daily_amt ; ;
		output &fileout;
	end;
%mend ;

%macro aggregate_by_month(filein,fileout,first_year,last_year,gross_daily_amt=);
	data  errors &fileout (drop =  temp1 temp2 );
	set &filein;
    %* abort if startdate or enddate are missing or enddate < startdate;
	if enddate = . or startdate = .  or enddate < startdate then abort ;

	do year = &first_year to &last_year ;
 		do month=1 to 12;
			st1=input("01JAN"||put(year,z4.),date9.);
			start_window=intnx('MONTH',st1,month-1,'S');
   			end_window1  =intnx('MONTH',st1,month,'S');
			end_window  =intnx('DAY',end_window1,-1,'S');
			temp1 = put(start_window,ddmmyy8.);
			temp2 = put(end_window,ddmmyy8.);
		%spells_days_calc(startdate,enddate,start_window,end_window,&fileout,&gross_daily_amt) ;
		end;
	end ;
 run;
%mend;

/* Mock benefit spells with a daily earnings rate. */
data benefit_spells;
	infile datalines dsd truncover;
	input snz_uid startdate :date9. enddate :date9. daily_amt;
	format startdate enddate date9.;
datalines;
1,15JAN2016,20MAR2016,42.50
2,01FEB2016,29FEB2016,38.00
3,10DEC2015,10JAN2016,50.00
;
run;

%aggregate_by_month(benefit_spells, monthly_days, 2016, 2016, gross_daily_amt=daily_amt);

proc print data=monthly_days;
	var snz_uid year month days gross_earnings_amt;
	format days 4. gross_earnings_amt dollar10.2;
	title "Benefit spell days and gross earnings, aggregated by calendar month (2016)";
run;
