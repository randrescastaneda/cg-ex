/*******************************************************************************
 project   : compound-gpid demo
 filename  : estimate_poverty.do
 date      : 2026-07-21
 author    : GPID
 purpose   : Reference poverty estimation for the synthetic two-round scenario.
             Builds a deflated, PPP-converted, person-weighted welfare aggregate
             and computes FGT(0,1,2) three ways: 2018 baseline, 2023 headline
             (all items), and 2023 comparable (common items only). The gap
             between the last two is the comparability artifact.
 inputs    : survey_2018.dta, survey_2023.dta
 outputs   : none (results to screen)
 units     : cons_* are NOMINAL local currency, household monthly totals.
             Line is $3.00 per person per day at 2021 PPP.
             Welfare = nominal LCU -> real 2021 (CPI, base 2021=100)
                       -> 2021 PPP USD (divide by PPP = 18 LCU per dollar).
*******************************************************************************/

version 17
clear all
set more off

* ---- 0. Settings -----------------------------------------------------------
local line 3.00        // 2021 PPP USD, per person per day
local ppp  18.0        // 2021 PPP conversion factor, LCU per international dollar

* ---- 1. Estimator (reusable for any round and any component set) ------------
run "do/programs.do"

* ---- 2. 2018 baseline (no supplementary module exists) ---------------------
use "survey_2018.dta", clear
estimate_fgt cons_food cons_nonfood, line(`line') ppp(`ppp') tag("2018 baseline")
scalar p2018 = r(fgt0)

* ---- 3. 2023 headline: sum every consumption column ------------------------
use "survey_2023.dta", clear
estimate_fgt cons_food cons_nonfood cons_supp, line(`line') ppp(`ppp') tag("2023 HEADLINE (all items)")
scalar p2023h = r(fgt0)

* ---- 4. 2023 comparable: common items only (drop the new module) -----------
estimate_fgt cons_food cons_nonfood, line(`line') ppp(`ppp') tag("2023 COMPARABLE (common items)")
scalar p2023c = r(fgt0)

* ---- 5. The comparability artifact -----------------------------------------
display as text   "{hline 64}"
display as result "Poverty change, 2018 to 2023  (line = \$3.00, 2021 PPP)"
display as text   "  Headline decline   : " as result %5.1f (p2018 - p2023h) ///
                  as text " points  (" as result %4.1f p2018 as text " to " ///
                  as result %4.1f p2023h as text ")"
display as text   "  Comparable decline : " as result %5.1f (p2018 - p2023c) ///
                  as text " points  (" as result %4.1f p2018 as text " to " ///
                  as result %4.1f p2023c as text ")"
display as text   "  Artifact           : " as result %5.1f (p2023c - p2023h) ///
                  as text " points of the reported fall"
display as text   "{hline 64}"
