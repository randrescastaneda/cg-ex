/*******************************************************************************
 project   : compound-gpid demo
 filename  : gen_synthetic_poverty.do
 date      : 2026-07-21
 author    : GPID
 purpose   : Generate a synthetic two-round poverty scenario in which the
             headline poverty decline is largely a comparability artifact
             (a supplementary consumption module added in 2023). Deflation is a
             routine correct step; the artifact is the only headline-overturner.
 inputs    : none (fully simulated)
 outputs   : survey_2018.dta, survey_2023.dta, macro_series.dta,
             region_crosswalk.dta
 note      : The shipped .dta files are the canonical demo data. Stata's RNG
             differs from the reference build, so re-running this reproduces the
             design within a few tenths of a point at N = 12,000.
*******************************************************************************/

version 17
clear all
set more off
set seed 20260721

* ---- 0. Settings -----------------------------------------------------------
local N    12000
local line 2.15                 // real 2018 prices, per person per day

* ---- 1. Survey generator ---------------------------------------------------
capture program drop gen_survey
program define gen_survey
    syntax , YEAR(integer) MU(real) SIG(real) CPI(real) ///
             BASE(real) SLOPE(real) OFFSET(integer) THREE(integer)

    clear
    quietly set obs 12000
    gen double z = rnormal()

    // comparable per-capita real daily welfare (2018 prices)
    gen double comp = exp(`mu' + `sig'*z)

    // 2023 supplementary module (new items), correlated with welfare; 0 in 2018
    gen double up = `base' + `slope'*z + rnormal()*0.06
    replace     up = 0 if up < 0
    replace     up = 0 if `base' == 0            // 2018 module does not exist
    gen double supp = comp*up

    // household structure: poorer households larger; better-off oversampled
    gen double hh_size = round(4.2 - 0.5*z + rnormal()*1.1)
    replace    hh_size = 1  if hh_size < 1
    replace    hh_size = 12 if hh_size > 12
    gen double p = 0.45 + 0.10*z
    replace    p = 0.25 if p < 0.25
    replace    p = 0.75 if p > 0.75
    gen double hh_weight = round(7.5/p, 0.001)

    // region: rank into 6 groups; capital skews richer
    gen double r = z + rnormal()*0.8
    xtile rgrp = r, nq(6)
    gen str3 region = ""
    if `three' == 1 {
        replace region = "NOR" if rgrp==1
        replace region = "SOU" if rgrp==2
        replace region = "EAS" if rgrp==3
        replace region = "WES" if rgrp==4
        replace region = "CEN" if rgrp==5
        replace region = "CAP" if rgrp==6
    }
    else {
        replace region = "N" if rgrp==1
        replace region = "S" if rgrp==2
        replace region = "E" if rgrp==3
        replace region = "W" if rgrp==4
        replace region = "C" if rgrp==5
        replace region = "K" if rgrp==6
    }

    // Engel food share: poorer households spend a larger share on food
    gen double fs = 0.62 - 0.09*z + rnormal()*0.04
    replace    fs = 0.25 if fs < 0.25
    replace    fs = 0.80 if fs > 0.80

    // nominal household monthly consumption (LCU) by component
    gen double fac      = hh_size*30*`cpi'/100
    gen double comp_nom = comp*fac
    gen double cons_food    = round(comp_nom*fs,     0.1)
    gen double cons_nonfood = round(comp_nom*(1-fs), 0.1)
    gen double cons_supp    = round(supp*fac,        0.1)
    gen double cpi = `cpi'
    gen long   hhid = _n + `offset'

    // inject a few realistic data-quality edge cases (~22 households)
    gen double u = runiform()
    sort u
    replace cons_food = .                      if _n <= 8               // missing food module
    replace cons_food = 0                      if _n > 8  & _n <= 14    // zero total
    replace cons_nonfood = 0                   if _n > 8  & _n <= 14
    replace cons_nonfood = -abs(cons_nonfood)  if _n > 14 & _n <= 20    // sign error
    drop u

    // keep only survey-realistic variables (analyst reconstructs the rest)
    if `three' == 1 drop cons_supp
    gen int year = `year'
    order hhid year region hh_size hh_weight cons_food cons_nonfood
    keep  hhid year region hh_size hh_weight cons_food cons_nonfood cons_supp cpi
    sort hhid
end

* ---- 2. Build the two rounds -----------------------------------------------
// 2018: no supplementary module (base 0), 3-letter regions, cpi 100
gen_survey , year(2018) mu(1.2539) sig(0.7732) cpi(100)    ///
            base(0) slope(0) offset(0) three(1)
save "survey_2018.dta", replace

// 2023: supplementary module present, 2-letter regions, cpi 127.63
gen_survey , year(2023) mu(1.3127) sig(0.8058) cpi(127.63) ///
            base(0.1421) slope(0.0341) offset(100000) three(0)
save "survey_2023.dta", replace

* ---- 3. National accounts and demographic series ---------------------------
clear
quietly set obs 11
gen int year = 2012 + _n                         // 2013..2023
gen double gdp_pc_real  = round(100*1.01 ^(year-2018), 0.01)   // ~1%/yr
gen double hfce_pc_real = round(100*1.015^(year-2018), 0.01)   // ~1.5%/yr
gen double hfce_pc_day  = round(6.549*1.015^(year-2018), 0.001) // real 2018 $/day
gen double cpi          = round(100*1.05 ^(year-2018), 0.01)   // ~5%/yr
gen double pop_index    = round(100*1.012^(year-2018), 0.01)
label var hfce_pc_day "NA household consumption per capita, real 2018 $/day"
save "macro_series.dta", replace

* ---- 4. Region crosswalk (codes changed between rounds) ---------------------
clear
input str3 region_2018 str1 region_2023 str8 region_name
"NOR" "N" "North"
"SOU" "S" "South"
"EAS" "E" "East"
"WES" "W" "West"
"CEN" "C" "Central"
"CAP" "K" "Capital"
end
save "region_crosswalk.dta", replace

display as result "Done. Generated survey_2018, survey_2023, macro_series, region_crosswalk."
