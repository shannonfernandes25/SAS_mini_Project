/*create a user defined library based on requirements */ 
libname mini "/home/u63405137/mini project" ; 
 
/*Execute this program to import xlsx file to SAS library */ 
/* replace option can be used to overwrite*/ 
options validvarname=v7 ; 
/*The excel sheet's file path is given in proc import*/ 
proc import datafile="/home/u63405137/mini project/Faculty_Demographics_RawData-2.xlsx"  
 dbms=xlsx out= mini.facultyDemographics;  
 /*out is provided to the user defined library */ 
 run ; 
  
/* complete proc contents step to list table and column attributes  */ 
proc contents  data=mini.facultydemographics ; 
run; 
/* complete proc freq step to list unique values and frequency*/ 
proc freq data=mini.facultydemographics ; 
run ; 
  
OPTIONS missing = ' '; 
data mini.PROJECT1 ; /* Data step creates data which is stored in library*/ 
 set  mini.facultydemographics ;/**/ 
 Gender= substr(Gender,1,1); /*Extracts 1 character starting from 1 letter of var Gender*/ 
 Cadre= Propcase(Cadre);/*changes case to proper case and overwrites value of same var*/ 
 drop m n o p q r s t u v w x y z ;/*Drops var m n o p q r s t u v w x y z from the columns*/ 
 /*Add if then statement */ 
 IF missing(cats(of _all_))/* to delete variables which are empty*/ 
 THEN DELETE; 
run ; 
 
/* to list unique values and frequency of project1 */ 
proc freq  data=mini.project1 ; 
run; 
 
/* execute proc sort step to sort according to conditions of ascending and descending */ 
proc sort data=mini.project1 ; 
by dept descending Cadre ; 
run ; 
 
data mini.project2 ; 
set mini.project1 ; 
age= yrdif ( DOB, Date(), "age");  
/*calculates precise age between 2 dates. DOB is var name, Date()is current date */ 
/* add if then statement*/ 
if Qualification = "PHD" then  Prefix='Dr.'; /* if then statement is complex add else if statement */ 
else if  Gender ="M" then Prefix= "Mr."; 
else if  Gender ="F" then Prefix ="Ms."; 
Name= Cats(Prefix,Name); /* concatenates 2 variable i.e, prefix to name*/ 
format age 3.0; /* formates to max 3 numbers without decimel */ 
drop Prefix ; /*drops Prefix from the columns*/ 
run; 
 
proc print data=mini.project2 ;  
/* creates a output report that would vanish when next set of codes is executed*/ 
var staff_id Name Cadre Qualification total_exp ; /*only 5 variables appear in the SAS table*/ 
by dept ; /*SAS tables appears according to ascending department names*/ 
/*provide titles to the SAS tables*/ 
title "NMAM Institute of Technology, Nitte, Karkala"; 
title2 "Faculty Demographics" ;  
title3 "Dept: Biotechnology Engineering"; 
title4 "Table 1. Department wise faculty list"; 
run ; 
 
proc freq  data=mini.project2 ; /* to list unique values and frequency of project2 */ 
table Gender/nocum  ; /* cumulative frequency and percent is not displayed*/ 
run; 
 
/*     creating pie chart using GUI in SAS    */ 
proc template; 
define statgraph SASStudio.Pie; 
begingraph; 
entrytitle "Pie Chart" / textattrs=(size=14); 
entryfootnote halign=center "Figure 1. Dept wise for number of faculty" / textattrs=(size=12); 
layout region; 
piechart category=Dept /; 
endlayout; 
endgraph; 
end; 
run; 
 
ods graphics / reset width=6.4in height=4.8in imagemap; 
proc sgrender template=SASStudio.Pie data=MINI.PROJECT1; 
run; 
ods graphics / reset; 
/********************************************/ 
 
/*          creating clustered bar chart using GUI in SAS        */ 
ods graphics / reset width=6.4in height=4.8in imagemap; 
proc sgplot data=MINI.PROJECT2; 
title height=14pt "Clustered Bar Chart"; 
footnote2 justify=center height=12pt "Figure 2. Dept wise cadre distribution"; 
vbar Dept / group=Cadre groupdisplay=cluster; 
yaxis grid; 
run; 
ods graphics / reset; 
title; 
footnote2; 
/*********************************************************************/ 
 
proc means data=mini.project2 ; 
class dept ; 
var Total_exp ; 
output out=mini.project3 mean=AvgExp; /**/ 
run; 
 
proc print data=mini.project3 ; 
format AvgExp 5.1; /* formates AvgExp to 5 digits with max 1 decimal */ 
var dept  AvgExp; 
where  _TYPE_ = 1; /**/ 
label dept= "department " ; /**/ 
title "Table 3. Average Experience of faculty department wise"; 
run; 
/*****************************************************************/ 
 
/*        creating box plot using GUI in SAS       */ 
ods graphics / reset width=6.4in height=4.8in imagemap; 
proc sgplot data=MINI.PROJECT3; 
title height=14pt "Box Plot"; 
footnote2 justify=center height=12pt "Figure3.Average Experience of faculty department wise"; 
vbox AvgExp / category=Dept; 
yaxis grid; 
run; 
ods graphics / reset; 
title; 
footnote2; 
 
/*************************************************************************/ 
data mini.demodemo ; 
set mini.project2 ; 
Seniority= yrdif (DOJ, Date()); /* DOJ is var name, Date()is current date*/ 
format Seniority 2.0 ; /* formates seniority to 2 digits with no decimal */ 
run; 
 
proc means data=mini.demodemo ;/*calculates summary statistics*/ 
class dept ; 
var Seniority ; /* var must be a numeric variable*/ 
output out=mini.demo1 mean=AVGSeniority ;  
run ; 
 
proc print data=mini.demo1 ; 
format  AVGSeniority 3.0 ; /* formates AVGSeniority to 3 digit with no decimal */ 
var dept AVGSeniority ; 
where _TYPE_ =1 ; /**/ 
label Dept= "Departmennt "; /**/ 
title " Table 4. Average Seniority of Faculty Department Wise "; 
run ; 
Title;  
/***************************************************************************/ 
 
/*             creating bar chart using GUI in SAS           */ 
ods graphics / reset width=6.4in height=4.8in imagemap; 
proc sgplot data=MINI.DEMO1; 
title height=14pt "BAR chart"; 
footnote2 justify=center height=12pt "figure 4.Average Seniority per Department"; 
vbar Dept / response=AVGSeniority; 
xaxis label="Department"; 
yaxis grid; 
run; 
ods graphics / reset; 
title; 
footnote2; 
 
/*     creating pie chart using GUI in SAS    */ 
proc template; 
define statgraph SASStudio.Pie; 
begingraph; 
entrytitle "Pie Chart" / textattrs=(size=14); 
entryfootnote halign=center "figure 5. Faculty  Residential Location Distribution" / textattrs=(size=12); 
layout region; 
piechart category=Residence /; 
endlayout; 
endgraph; 
end; 
run; 
 
ods graphics / reset width=6.4in height=4.8in imagemap; 
proc sgrender template=SASStudio.Pie data=MINI.PROJECT2; 
run; 
ods graphics / reset; 
 
/**************************************************************************/ 
/*        creating box plot using GUI in SAS       */ 
ods graphics / reset width=6.4in height=4.8in imagemap; 
proc sgplot data=MINI.PROJECT2; 
title height=14pt "Box Plot"; 
footnote2 justify=center height=12pt "Figure 6. Average Journals Published according to total experiance"; 
vbox Journals / category=Total_Exp group=Dept; 
xaxis label="Total Experience"; 
yaxis max=250 grid; 
run; 
ods graphics / reset; 
title; 
footnote2; 
 
/* ************************    final print ****************************************   */ 
/****************************************************************************************/ 
/*********************************************************************************/ 
 
/* execute ODS pdf open to close in single execution */ 
ods pdf file="/home/u63405137/mini project/_Report.pdf" 
style=HTMLBLue startpage=no; /* if startpage is given yes, it will fill the page */ 
 
proc print data=mini.project2 ; 
var staff_id Name Cadre Qualification total_exp ; 
by dept ; /* sorted by ascending order of department */ 
title "NMAM Institute of Technology, Nitte, Karkala"; 
title2 "Faculty Demographics" ;  
title3 "Dept: Biotechnology Engineering"; 
title4 "Table 1. Department wise faculty list"; 
run ; 
title ; 
 
proc freq  data=mini.project1  ; 
table Gender/nocum  ; /* cumulative frequency and percent is not displayed */ 
title "Table 2 Faculty Summary Statistics" ; 
run; 
 
/*       creating pie chart using GUI in SAS      */ 
proc template; 
define statgraph SASStudio.Pie; 
begingraph; 
entrytitle "Pie Chart" / textattrs=(size=14); 
entryfootnote halign=center "Figure 1. Dept wise for number of faculty" / textattrs=(size=12); 
layout region; 
piechart category=Dept /; 
endlayout; 
endgraph; 
end; 
run; 
 
ods graphics / reset width=6.4in height=4.8in imagemap; 
proc sgrender template=SASStudio.Pie data=MINI.PROJECT1; 
run; 
ods graphics / reset; 
/****************************************************/ 
 
/*       creating clustered bar chart using GUI in SAS        */ 
ods graphics / reset width=6.4in height=4.8in imagemap; 
proc sgplot data=MINI.PROJECT1; 
title height=14pt "Clustered Bar Chart"; 
footnote2 justify=center height=12pt "Figure 2. Dept wise cadre distribution"; 
vbar Dept / group=Cadre groupdisplay=cluster; 
yaxis grid; 
run; 
ods graphics / reset; 
title; 
footnote2; 
/************************************************************/ 
 
proc print data=mini.project3 ; 
format AvgExp 5.1; /* formates AvgExp to 5 digit with max 1 decimal */ 
var dept  AvgExp; 
where  _TYPE_ = 1; /**/ 
label dept= "department " ; /**/ 
title "Table 3. Average Experience of faculty department wise"; 
run; 
title ; 
/*            creating box plot using GUI in SAS                   */ 
ods graphics / reset width=6.4in height=4.8in imagemap; 
proc sgplot data=MINI.PROJECT3; 
title height=14pt "Box Plot"; 
footnote2 justify=center height=12pt "Figure3.Average Experience of faculty department wise"; 
vbox AvgExp / category=Dept; 
yaxis grid; 
run; 
ods graphics / reset; 
title; 
footnote2; 
/**********************************************************************/ 
 
proc print data=mini.demo1 ; 
format  AVGSeniority 3.0 ; /* formates AVGSeniority to 3 digits with no decimel */ 
var dept AVGSeniority ;  
where _TYPE_ =1 ; /**/ 
label Dept= "Departmennt "; /**/ 
title " Table 4. Average Seniority of Faculty Department Wise "; 
run ; 
 
/*     creating bar chart using GUI in SAS      */ 
ods graphics / reset width=6.4in height=4.8in imagemap; 
proc sgplot data=MINI.DEMO1; 
title height=14pt "BAR chart"; 
footnote2 justify=center height=12pt "Figure4.Average Seniority per Department"; 
vbar Dept / response=AVGSeniority; 
xaxis label="Department"; 
yaxis grid; 
run; 
ods graphics / reset; 
title; 
footnote2; 
 
/*     creating pie chart using GUI in SAS    */ 
proc template; 
define statgraph SASStudio.Pie; 
begingraph; 
entrytitle "Pie Chart" / textattrs=(size=14); 
entryfootnote halign=center "figure 5. Faculty  Residential Location Distribution" / textattrs=(size=12); 
layout region; 
piechart category=Residence /; 
endlayout; 
endgraph; 
end; 
run; 
 
ods graphics / reset width=6.4in height=4.8in imagemap; 
proc sgrender template=SASStudio.Pie data=MINI.PROJECT2; 
run; 
ods graphics / reset; 
/*******************************************************/ 
/*        creating box plot using GUI in SAS       */ 
ods graphics / reset width=6.4in height=4.8in imagemap; 
proc sgplot data=MINI.PROJECT2; 
title height=14pt "Box Plot"; 
footnote2 justify=center height=12pt "Figure 6. Average Journals Published according to total experiance"; 
vbox Journals / category=Total_Exp group=Dept; 
xaxis label="Total Experience"; 
yaxis max=250 grid; 
run; 
ods graphics / reset; 
title; 
footnote2; 
 
ods _all_ close; 
/*A pdf file is generated in mini project folder with name project_report.pdf, download this file */ 
