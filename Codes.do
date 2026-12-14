**Submission Details**
*Name: Srijayalakshmi Venkatesh
*Subject Code - Subject Name: ECO634 - Public Economics
*AU ID: AU2518019


cd "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels"


***DATA CLEANING***


**Step 1**

import delimited "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\basic-details-of-schools-edited.csv", bindquote(strict) clear
replace state_name = trim(itrim(upper(state_name)))
replace state_name = "BIHAR" if state_name == "JHARKHAND"
replace state_name = "MADHYA PRADESH" if state_name == "CHHATTISGARH"
replace state_name = "UTTAR PRADESH" if state_name == "UTTARANCHAL" | state_name == "UTTARAKHAND"
replace state_name = "ODISHA" if state_name == "ORISSA"
replace state_name = "PUDUCHERRY" if state_name == "PONDICHERRY"
drop if state_name == "JAMMU & KASHMIR"
rename state_name state
keep if class_to == 4 | class_to == 5
drop if i_students == 0 | ii_students == 0 | iii_students == 0 | iv_students == 0 | v_students == 0
gen totalstudents_primary = i_students + ii_students + iii_students + iv_students + v_students
gen pupil_teacher_ratio = totalstudents_primary/total_teachers
gen student_classroom_ratio = totalstudents_primary/class_rooms
format totalstudents_primary %15.0f
format pupil_teacher_ratio student_classroom_ratio %15.2f
capture mkdir "Panels"
save "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\primary_schools_cleaned.dta", replace


**Step 2**

use "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\primary_schools_cleaned.dta", clear
expand (2011 - year_of_establishment + 1)
bysort id: gen year = year_of_establishment + _n - 1
keep if year >= 1991 & year <= 2011
replace state = trim(itrim(upper(state)))
destring year, replace force
collapse (count) num_schools = id, by(state year) 
format num_schools %15.0f
save "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\state_year_counts.dta", replace


**Step 3**

use "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\primary_schools_cleaned.dta", clear
describe state year
expand (2011 - year_of_establishment + 1) if year_of_establishment <= 2011
bysort id: gen year = year_of_establishment + _n - 1
keep if year >= 1991 & year <= 2011
collapse (mean) avg_pupil_teacher_ratio = pupil_teacher_ratio (mean) avg_student_classroom_ratio = student_classroom_ratio, by(state year)
replace state = trim(itrim(upper(state)))
destring year, replace force
format avg_pupil_teacher_ratio avg_student_classroom_ratio %15.2f
capture mkdir "Panels"
save "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\state_year_averages.dta", replace


**Step 4**

use "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\state_year_counts.dta", clear
replace state = trim(itrim(upper(state)))
destring year, replace force
merge 1:1 state year using "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\state_year_averages.dta"
tab _merge
keep if _merge == 3
drop _merge
keep state year num_schools avg_pupil_teacher_ratio avg_student_classroom_ratio
format num_schools %15.0f
format avg_pupil_teacher_ratio avg_student_classroom_ratio %15.2f
order state year num_schools avg_pupil_teacher_ratio avg_student_classroom_ratio
save "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\state_year_panel_final.dta", replace


**Step 5**

*1991*
import delimited "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Census\Age Group and Place of Residence - 1991.csv", clear varnames(1) bindquote(strict)
drop if _n == 1
destring totalmale totalfemale ruralmale ruralfemale urbanmale urbanfemale, replace
replace agegroup = "10-14" if agegroup == "Oct-14"
replace agegroup = "5-9" if agegroup == "05-Sept" | agegroup == "5-Sept"
keep if agegroup == "0-4" | agegroup == "5-9"
keep if statecode > 0 & disttcode == 0
gen state_name = upper(name)
keep state_name agegroup totalmale totalfemale
generate totalpersons = totalmale + totalfemale
replace state_name = subinstr(state_name, "STATE-", "", .)
replace state_name = subinstr(state_name, " U.T.", "", .)
replace state_name = trim(state_name)
replace state_name = "BIHAR" if state_name == "JHARKHAND"
replace state_name = "MADHYA PRADESH" if state_name == "CHHATTISGARH"
replace state_name = "UTTAR PRADESH" if state_name == "UTTARANCHAL" | state_name == "UTTARAKHAND"
replace state_name = "ODISHA" if state_name == "ORISSA"
replace state_name = "PUDUCHERRY" if state_name == "PONDICHERRY"
drop if state_name == "JAMMU & KASHMIR"
rename state_name STATE_NAME
replace agegroup = "0-9"
gen is_ut = 0
replace is_ut = 1 if inlist(STATE_NAME, "ANDAMAN & NICOBAR ISLANDS", "CHANDIGARH", "DADRA & NAGAR HAVELI")
replace is_ut = 1 if inlist(STATE_NAME, "DAMAN & DIU", "LAKSHADWEEP", "PUDUCHERRY", "PONDICHERRY")
replace is_ut = 1 if inlist(STATE_NAME, "DELHI", "NCT OF DELHI", "D & N HAVELI")
drop if is_ut == 1
drop is_ut
drop if STATE_NAME == "INDIA"
collapse (sum) totalpersons, by(STATE_NAME agegroup)
drop agegroup
rename totalpersons pop1991
format pop1991 %15.0f
save "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\Processed_1991.dta", replace

*2001*
import delimited "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Census\Age Group and Place of Residence - 2001.csv", clear varnames(1) bindquote(strict)
destring statecode disttcode tehsilcode, replace
replace agegroup = "10-14" if agegroup == "Oct-14"
replace agegroup = "5-9" if agegroup == "05-Sept" | agegroup == "5-Sept"
keep if agegroup == "0-4" | agegroup == "5-9"
keep if inlist(agegroup, "0-4", "5-9")
keep if statecode > 0 & disttcode == 0 & tehsilcode == 0
keep areaname agegroup totalpersons
rename areaname STATE_NAME
replace STATE_NAME = trim(STATE_NAME)
replace STATE_NAME = "BIHAR" if STATE_NAME == "JHARKHAND"
replace STATE_NAME = "MADHYA PRADESH" if STATE_NAME == "CHHATTISGARH"
replace STATE_NAME = "UTTAR PRADESH" if STATE_NAME == "UTTARANCHAL" | STATE_NAME == "UTTARAKHAND"
replace STATE_NAME = "ODISHA" if STATE_NAME == "ORISSA"
replace STATE_NAME = "PUDUCHERRY" if STATE_NAME == "PONDICHERRY"
drop if STATE_NAME == "JAMMU & KASHMIR"
replace agegroup = "0-9"
gen is_ut = 0
replace is_ut = 1 if inlist(STATE_NAME, "ANDAMAN & NICOBAR ISLANDS", "CHANDIGARH", "DADRA & NAGAR HAVELI")
replace is_ut = 1 if inlist(STATE_NAME, "DAMAN & DIU", "LAKSHADWEEP", "PUDUCHERRY", "PONDICHERRY")
replace is_ut = 1 if inlist(STATE_NAME, "DELHI", "NCT OF DELHI", "D & N HAVELI")
drop if is_ut == 1
drop is_ut
drop if STATE_NAME == "INDIA"
collapse (sum) totalpersons, by(STATE_NAME agegroup)
rename totalpersons pop2001
format pop2001 %15.0f
drop agegroup
save "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\Processed_2001.dta", replace

*2011*
import delimited "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Census\Age Group and Place of Residence - 2011.csv", clear varnames(1) bindquote(strict)
destring statecode disttcode, replace
rename areaname state_name
replace agegroup = "10-14" if agegroup == "Oct-14"
replace agegroup = "5-9" if agegroup == "05-Sept" | agegroup == "5-Sept"
keep if agegroup == "0-4" | agegroup == "5-9"
keep if inlist(agegroup, "0-4", "5-9")
keep if statecode > 0 & disttcode == 0
keep state_name agegroup totalpersons
replace state_name = subinstr(state_name, "State - ", "", .)
split state_name, parse(" (")
replace state_name = state_name1
drop state_name1 state_name2
rename state_name STATE_NAME
replace STATE_NAME = trim(STATE_NAME)
replace STATE_NAME = "BIHAR" if STATE_NAME == "JHARKHAND"
replace STATE_NAME = "MADHYA PRADESH" if STATE_NAME == "CHHATTISGARH"
replace STATE_NAME = "UTTAR PRADESH" if STATE_NAME == "UTTARANCHAL" | STATE_NAME == "UTTARAKHAND"
replace STATE_NAME = "ODISHA" if STATE_NAME == "ORISSA"
replace STATE_NAME = "PUDUCHERRY" if STATE_NAME == "PONDICHERRY"
drop if STATE_NAME == "JAMMU & KASHMIR"
replace agegroup = "0-9"
gen is_ut = 0
replace is_ut = 1 if inlist(STATE_NAME, "ANDAMAN & NICOBAR ISLANDS", "CHANDIGARH", "DADRA & NAGAR HAVELI")
replace is_ut = 1 if inlist(STATE_NAME, "DAMAN & DIU", "LAKSHADWEEP", "PUDUCHERRY", "PONDICHERRY")
replace is_ut = 1 if inlist(STATE_NAME, "DELHI", "NCT OF DELHI", "D & N HAVELI")
drop if is_ut == 1
drop is_ut
drop if STATE_NAME == "INDIA"
collapse (sum) totalpersons, by(STATE_NAME agegroup)
rename totalpersons pop2011
format pop2011 %15.0f
drop agegroup
save "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\Processed_2011.dta", replace

*Merge*
use "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\Processed_1991.dta", clear
merge 1:1 STATE_NAME using "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\Processed_2001.dta", nogenerate
merge 1:1 STATE_NAME using "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\Processed_2011.dta", nogenerate
drop if missing(pop1991, pop2001, pop2011, STATE_NAME)
save "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\Final_Panel_0-9_AgeGroup.dta", replace
export delimited using "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\Final_Panel_0-9_AgeGroup.csv", replace

*Intrapolation*
forval y = 1992/2000 {
	gen pop`y' = pop1991 + ((pop2001 - pop1991) / 10) * (`y' - 1991)
}
forval y = 2002/2010 {
	gen pop`y' = pop2001 + ((pop2011 - pop2001) / 10) * (`y' - 2001)
}
order STATE_NAME pop1991 pop1992 pop1993 pop1994 pop1995 pop1996 pop1997 pop1998 pop1999 pop2001 pop2002 pop2003 pop2004 pop2005 pop2006 pop2007 pop2008 pop2009 pop2010 pop2011
reshape long pop, i(STATE_NAME) j(year)
rename pop population
rename STATE_NAME state
save "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\population_interpolated.dta", replace


**Step 6**

use "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\state_year_panel_final.dta", clear
merge 1:1 state year using "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\population_interpolated.dta"
tab _merge
keep if _merge == 3
drop _merge
order state year population num_schools avg_pupil_teacher_ratio avg_student_classroom_ratio
save "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\merged_data.dta", replace


**Step 7**

clear
input str30 state mdm_start_year
"ANDHRA PRADESH" 2003
"ARUNACHAL PRADESH" 2004
"ASSAM" 2005
"BIHAR" 2005
"CHHATTISGARH" 2002
"DADAR & NAGAR HAVELI" 2002
"DAMAN & DIU" 2003
"HARYANA" 2004
"HIMACHAL PRADESH" 2004
"JAMMU & KASHMIR" 2005
"KARNATAKA" 2003
"MADHYA PRADESH" 2004
"MAHARASHTRA" 2003
"MANIPUR" 2004
"MEGHALAYA" 2003
"MIZORAM" 2006
"ODISHA" 2004
"PUNJAB" 2004
"RAJASTHAN" 2002
"SIKKIM" 2002
"TRIPURA" 2003
"UTTAR PRADESH" 2004
"UTTRANCHAL" 2003
"WEST BENGAL" 2005
end

expand 21
bysort state: gen year = 1990 + _n
keep if year <= 2011

gen mdm_program = 0
replace mdm_program = (year + 1 - mdm_start_year) if year >= mdm_start_year

save "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\mdm_years.dta", replace

use "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\merged_data.dta", clear

merge 1:1 state year using "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\mdm_years.dta"

keep if _merge == 3
drop _merge
save "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\final_panel.dta", replace


**Step 8**

use "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\final_panel.dta", clear
gen pc_school = num_schools / population
save "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\final_analysis_ready.dta", replace
summarize pc_school avg_pupil_teacher_ratio avg_student_classroom_ratio mdm_program // Verify the data summary


***DATA ANALYSIS***


**Plot the average of pc_school, pupil-teacher ratio and students per classroom over the years for national average**

use "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\final_analysis_ready.dta", clear
local graphdir "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Graphs"
local years "1991(2)2011"
preserve
collapse (mean) pc_school avg_pupil_teacher_ratio avg_student_classroom_ratio, by(year)
line pc_school year, lcolor(navy) lwidth(medthick) title("National Average: Schools Per Capita") ytitle("Schools / 0-9 Population") xtitle("Year") xlabel(`years') // Plot 1: National Average Schools Per Capita
graph export "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Graphs\national_pc_school.png", as(png) replace

line avg_pupil_teacher_ratio year, lcolor(maroon) lwidth(medthick) title("National Average: Pupil-Teacher Ratio") ytitle("Students per Teacher") xtitle("Year") xlabel(`years') // Plot 2: National Average Pupil-Teacher Ratio
graph export "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Graphs\national_ptr.png", as(png) replace

line avg_student_classroom_ratio year, lcolor(forest_gold) lwidth(medthick) title("National Average: Students per Classroom") ytitle("Students per Room") xtitle("Year") xlabel(`years') // Plot 3: National Average Students per Classroom
graph export "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Graphs\national_classroom_ratio.png", as(png) replace
restore


**Regression Equations (2.2, 2.3, 2.4)**

use "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Panels\final_analysis_ready.dta", clear
encode state, gen(state_id)
xtset state_id year

gen pop_x_mdm = population * mdm_program // interaction term for Model 2

*2.2 Outcome: pc_school
reghdfe pc_school population mdm_program, absorb(state_id year)
eststo reg2_2_1

reghdfe pc_school population mdm_program pop_x_mdm, absorb(state_id year)
eststo reg2_2_2

esttab reg2_2_1 reg2_2_2 using "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Results\Regression_Results_2_2.rtf", replace star(* 0.10 ** 0.05 *** 0.01) b(%15.9f) se(%15.9f) compress nogaps label title("Impact of MDM Program on School Infrastructure") mtitle("pc_school" "pc_school with Interaction") // Output results to a table

*2.3 Outcome: avg_pupil_teacher_ratio
reghdfe avg_pupil_teacher_ratio population mdm_program, absorb(state_id year)
eststo reg2_3_1

reghdfe avg_pupil_teacher_ratio population mdm_program pop_x_mdm, absorb(state_id year)
eststo reg2_3_2

esttab reg2_3_1 reg2_3_2 using "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Results\Regression_Results_2_3.rtf", replace star(* 0.10 ** 0.05 *** 0.01) b(%15.9f) se(%15.9f) compress nogaps label title("Impact of MDM Program on School Infrastructure") mtitle("avg_pupil_teacher_ratio" "avg_pupil_teacher_ratio with interaction") // Output results to a table

*2.4 Outcome: avg_student_classroom_ratio
reghdfe avg_student_classroom_ratio population mdm_program, absorb(state_id year)
eststo reg2_4_1

reghdfe avg_student_classroom_ratio population mdm_program pop_x_mdm, absorb(state_id year)
eststo reg2_4_2

esttab reg2_4_1 reg2_4_2 using "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Results\Regression_Results_2_4.rtf", replace star(* 0.10 ** 0.05 *** 0.01) b(%15.9f) se(%15.9f) compress nogaps label title("Impact of MDM Program on School Infrastructure") mtitle("avg_student_classroom_ratio" "avg_student_classroom_ratio with Interaction") // Output results to a table

*2.5 Robustness Check

gen mdm_dummy = (mdm_program > 0) // Create the MDM dummy variable. It is 1 if year is greater than or equal to the start year, 0 otherwise
gen pop_x_dummy = population * mdm_dummy

*2.5a Rerunning with the dummy: pc_school
reghdfe pc_school population mdm_dummy pop_x_dummy, absorb(state_id year)
eststo reg2_5_robust_1

esttab reg2_2_2 reg2_5_robust_1 using "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Results\Regression_Results_Robustness_1.rtf", replace star(* 0.10 ** 0.05 *** 0.01) b(%15.9f) se(%15.9f) compress nogaps label title("Robustness: Per Capita Schools") mtitle("Continuous MDM" "Dummy MDM") // Compare results

*2.5b Rerunning with the dummy: avg_pupil_teacher_ratio
reghdfe avg_pupil_teacher_ratio population mdm_dummy pop_x_dummy, absorb(state_id year)
eststo reg2_5_robust_2

esttab reg2_3_2 reg2_5_robust_2 using "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Results\Regression_Results_Robustness_2.rtf", replace star(* 0.10 ** 0.05 *** 0.01) b(%15.9f) se(%15.9f) compress nogaps label title("Robustness: avg_pupil_teacher_ratio") mtitle("Continuous MDM" "Dummy MDM") // Compare results

*2.5c Rerunning with the dummy: avg_student_classroom_ratio
reghdfe avg_student_classroom_ratio population mdm_dummy pop_x_dummy, absorb(state_id year)
eststo reg2_5_robust_3

esttab reg2_4_2 reg2_5_robust_3 using "D:\Srijayalakshmi\AHMEDABAD UNIVERSITY\SEMESTER 2\ECO634\Mid-Sem\Results\Regression_Results_Robustness_3.rtf", replace star(* 0.10 ** 0.05 *** 0.01) b(%15.9f) se(%15.9f) compress nogaps label title("Robustness: avg_student_classroom_ratio") mtitle("Continuous MDM" "Dummy MDM") // Compare results
