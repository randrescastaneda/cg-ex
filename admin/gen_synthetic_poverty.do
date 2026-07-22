/*******************************************************************************
 project   : compound-gpid demo
 filename  : gen_synthetic_poverty.do
 date      : 2026-07-21
 author    : GPID
 purpose   : Generate a synthetic two-round poverty scenario in which the
             headline poverty decline is largely a comparability artifact
             (a supplementary consumption module added in 2023). Deflation and
             PPP conversion are routine correct steps; the artifact is the only
             headline-overturner.
 inputs    : none (fully simulated)
 outputs   : survey_2018.dta, survey_2023.dta, macro_series.dta,
             region_crosswalk.dta
 units     : cons_* are NOMINAL local currency, household monthly totals.
             Poverty line is $3.00 per person per day at 2021 PPP.
             Reference year is 2021: CPI base 2021 = 100, PPP = 18 LCU per $.
 note      : The shipped .dta files are the canonical demo data. Stata's RNG
             differs from the reference build, so re-running this reproduces the
             design within a few tenths of a point at N = 12,000.
*******************************************************************************/

version 17
clear all
set more off
set seed 20260721
global proj_dir "/Users/acastanedaa/Library/CloudStorage/OneDrive-WBG/Documents/temp/cg-ex/"
* ---- 0. Settings -----------------------------------------------------------
local line 3.00                 // 2021 PPP USD, per person per day
local ppp  18.0                 // 2021 PPP conversion factor, LCU per int. dollar

* ---- 1. Survey generator ---------------------------------------------------
capture program drop gen_survey
program define gen_survey
    syntax , YEAR(integer) MU(real) SIG(real) CPI(real) PPP(real) ///
             BASE(real) SLOPE(real) OFFSET(integer) THREE(integer)

    clear
    quietly set obs 12000
    gen double z = rnormal()

    // comparable per-capita real welfare, 2021 PPP USD per day
    gen double comp = exp(`mu' + `sig'*z)

    // 2023 supplementary module (new items), correlated with welfare; 0 in 2018
    gen double up = `base' + `slope'*z + rnormal()*0.06
    replace     up = 0 if up < 0
    replace     up = 0 if `base' == 0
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

    // nominal household monthly consumption (LCU): $/day -> LCU via PPP and CPI
    gen double fac      = hh_size*30*(`cpi'/100)*`ppp'
    gen double comp_nom = comp*fac
    gen double cons_food    = round(comp_nom*fs,     0.1)
    gen double cons_nonfood = round(comp_nom*(1-fs), 0.1)
    gen double cons_supp    = round(supp*fac,        0.1)
    gen double cpi = `cpi'
    gen long   hhid = _n + `offset'

    // inject a few realistic data-quality edge cases (~22 households)
    gen double u = runiform()
    sort u
    replace cons_food = .                      if _n <= 8
    replace cons_food = 0                      if _n > 8  & _n <= 14
    replace cons_nonfood = 0                   if _n > 8  & _n <= 14
    replace cons_nonfood = -abs(cons_nonfood)  if _n > 14 & _n <= 20
    drop u

    gen int year = `year'
    order hhid year region hh_size hh_weight cons_food cons_nonfood
    keep  hhid year region hh_size hh_weight cons_food cons_nonfood cons_supp cpi
    sort hhid
    if `three' == 1 local vars "cons_food cons_nonfood"
    else local vars "cons_food cons_nonfood cons_supp"
    egen double agg = rowtotal(`vars')

    // per-capita daily welfare: deflate to 2021 prices, convert to 2021 PPP USD
    gen double cons_tot = agg/hh_size/30/(cpi/100)/`ppp'
end

* ---- 2. Build the two rounds -----------------------------------------------
// 2018: no supplementary module (base 0), 3-letter regions, CPI 86.38 (2021=100)
clear
gen_survey , year(2018) mu(1.5870) sig(0.7732) cpi(86.38) ppp(`ppp') ///
            base(0) slope(0) offset(0) three(1)
save "$proj_dir/data/survey_2018.dta", replace

// 2023: supplementary module present, 2-letter regions, CPI 110.25 (2021=100)
gen_survey , year(2023) mu(1.6458) sig(0.8058) cpi(110.25) ppp(`ppp') ///
            base(0.1421) slope(0.0341) offset(100000) three(0)
save "$proj_dir/data/survey_2023.dta", replace

* ---- 3. National accounts and demographic series (reference year 2021) -----
clear
quietly set obs 11
gen int year = 2012 + _n                                          // 2013..2023
gen double gdp_pc_real  = round(100*1.01 ^(year-2021), 0.01)      // ~1%/yr
gen double hfce_pc_real = round(100*1.015^(year-2021), 0.01)      // ~1.5%/yr
gen double hfce_pc_day  = round(9.156*1.015^(year-2018), 0.001)   // 2021 PPP $/day
gen double cpi          = round(100*1.05 ^(year-2021), 0.01)      // base 2021 = 100
gen double ppp_2021     = 18.0                                     // LCU per int. $
gen double pop_index    = round(100*1.012^(year-2021), 0.01)
label var hfce_pc_day "NA household consumption per capita, 2021 PPP $/day"
label var ppp_2021    "2021 PPP conversion factor, LCU per international dollar"
save "data/macro_series.dta", replace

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
