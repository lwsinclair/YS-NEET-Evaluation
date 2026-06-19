/* Bundle derived from FORMATS_new.sas in the YS-NEET-Evaluation repo.        */
/* The PROC FORMAT definitions below are taken from that file (the benefit,   */
/* NCEA attainment, school-intervention and education-level maps used         */
/* throughout the monthly/annual indicator pipeline). A small DATA step and   */
/* PROC FREQ apply them to a handful of sample records so the format logic    */
/* exercises end to end.                                                      */

proc format;
value $bennewgp

'020'=	"Invalid's Benefit"
'320'=	"Invalid's Benefit"

'330'=	"Widow's Benefit"
'030'=	"Widow's Benefit"

'040'=	"Orphan's and Unsupported Child's benefits"
'044'=	"Orphan's and Unsupported Child's benefits"
'340'=	"Orphan's and Unsupported Child's benefits"
'344'=	"Orphan's and Unsupported Child's benefits"

'115'=	"Unemployment Benefit and Unemployment Benefit Hardship"
'604'=	"Unemployment Benefit and Unemployment Benefit Hardship"
'605'=	"Unemployment Benefit and Unemployment Benefit Hardship"
'610'=	"Unemployment Benefit and Unemployment Benefit Hardship"

'313'=  "Domestic Purposes related benefits"
'365'=	"Sole Parent Support "					/* renamed */

'600'=	"Sickness Benefit and Sickness Benefit Hardship"
'601'=	"Sickness Benefit and Sickness Benefit Hardship"

'602'=	"Job Search Allowance and Independant Youth Benefit"
'603'=	"Job Search Allowance and Independant Youth Benefit"

'000'=	"No Benefit"
'839'=	"Non Beneficiary"

/* new codes */
'370'=  "Supported Living Payment related"
'675'=  "Job Seeker related"
'500'=  "Work Bonus"
;
run;

proc format;
value ha_grp
42,41,40,39,38,37,36,35='NCEA level 3 or above'
29,28,27,26,25='Level 2 Qualification'
19,18,17,16,15='NCEA level 1 Qualification'
0,.='No Formal NCEA Attainment';
run;

proc format;
	value interv_grp
		5='ESOL'
		6,17='AlTED'
		7='SUSP'
		8='STAND'
		9,32='TRUA'
		12,26,29,24,25,27,28,30='SEDU'
		10='EARLEX'
		11='HOMESCH'
		13,14='BOARD'
		16,31='OTHINT'
		33='HEALTH'
		34,35='SECTER'
		37='IRF';
run;

proc format;
	value $BDD_edu
		'A', 'B', 'I' = "0"
		'C', 'J' = "1"
		'D', 'F', 'K' = "2"
		'E', 'L','M','G'= "3"
		'H' = "4"
		other = " "
	;
run;

/* Apply the formats to a small sample of youth records. */
data youth;
	infile datalines dsd truncover;
	input snz_uid ben_code $ ha_code interv_code edu_code $;
datalines;
1,115,27,7,C
2,365,38,9,H
3,602,16,8,A
4,839,42,34,E
5,000,0,17,L
6,604,28,32,B
7,500,35,11,D
8,370,15,5,J
;
run;

proc freq data=youth;
	format ben_code $bennewgp. ha_code ha_grp. interv_code interv_grp. edu_code $BDD_edu.;
	tables ben_code ha_code interv_code edu_code / missing;
	title "Formatted distribution of benefit, attainment, intervention and education codes";
run;
