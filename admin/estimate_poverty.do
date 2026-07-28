/*******************************************************************************
 project   : compound-gpid demo
 filename  : estimate_poverty.do
 date      : 2026-07-27
 author    : GPID
 purpose   : ANSWER KEY. Facilitator reference, not for the public run.
             Builds a deflated, PPP-converted, person-weighted welfare aggregate
             and computes FGT(0,1,2) two ways in each round: the HEADLINE
             (food + nonfood + own) and the CORE (food + nonfood). cons_own is
             present in both rounds, but its measurement was broadened in 2023,
             so the headline is not comparable across rounds and the core is.
             The headline falls about 6 points; the core is flat. That gap is
             the artifact.

             This shows the artifact at the aggregate. It does not localize it.
             The data also carry sector (urban, rural_nonag, rural_ag) and
             educ_years, and macro_series carries va_agriculture_real. Those are
             the inputs for the diagnostic phase (growth incidence, sectoral and
             Datt Ravallion decomposition, regression counterfactual), which is
             where the artifact is pinned to rural farm. Leave that to the work
             phase. See SOLUTION_NOTE.md for the full answer key.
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
capture program drop estimate_fgt
program define estimate_fgt, rclass
    syntax varlist(numeric), LINE(real) PPP(real) TAG(string)

    preserve

    // welfare aggregate: sum the requested components (nominal LCU, monthly hh)
    tempvar agg nmiss rmin welf_pc_ppp_day pw poor pgap pgap2
    egen double `agg'   = rowtotal(`varlist')
    egen        `nmiss' = rowmiss(`varlist')
    egen double `rmin'  = rowmin(`varlist')

    // per-capita daily welfare: deflate to 2021 prices, convert to 2021 PPP USD
    gen double `welf_pc_ppp_day' = `agg'/hh_size/30/(cpi/100)/`ppp'

    // valid sample: no missing or negative components, strictly positive welfare
    quietly count if `nmiss'>0 | `rmin'<0 | `welf_pc_ppp_day'<=0 | missing(`welf_pc_ppp_day')
    local ndrop = r(N)
    quietly drop if `nmiss'>0 | `rmin'<0 | `welf_pc_ppp_day'<=0 | missing(`welf_pc_ppp_day')

    // person weight = household weight times household size
    gen double `pw'    = hh_weight*hh_size
    gen double `poor'  = `welf_pc_ppp_day' < `line'
    gen double `pgap'  = max(0, (`line' - `welf_pc_ppp_day')/`line')
    gen double `pgap2' = `pgap'^2

    // design-based estimates. NOTE: this data has weights but no PSU/strata,
    // so households act as PSUs and standard errors are approximate.
    svyset hhid [pw=`pw']
    quietly svy: mean `poor' `pgap' `pgap2'
    local fgt0 = _b[`poor']*100
    local se0  = _se[`poor']*100
    local fgt1 = _b[`pgap']*100
    local fgt2 = _b[`pgap2']*100
    quietly svy: mean `welf_pc_ppp_day'
    local wmean  = _b[`welf_pc_ppp_day']
    local nvalid = _N

    restore

    display as text   "{hline 64}"
    display as result "`tag'"
    display as text   "  valid households   : " as result %9.0fc `nvalid' ///
                      as text "  (dropped `ndrop')"
    display as text   "  mean welfare ($/day): " as result %9.3f `wmean'
    display as text   "  FGT0 headcount (%)  : " as result %9.2f `fgt0' ///
                      as text "  (se " as result %4.2f `se0' as text ")"
    display as text   "  FGT1 gap (%)        : " as result %9.2f `fgt1'
    display as text   "  FGT2 severity (%)   : " as result %9.2f `fgt2'

    return scalar fgt0 = `fgt0'
    return scalar fgt1 = `fgt1'
    return scalar fgt2 = `fgt2'
    return scalar mean = `wmean'
end

* ---- 2. Headline aggregate, both rounds (food + nonfood + own) --------------
use "survey_2018.dta", clear
estimate_fgt cons_food cons_nonfood cons_own, line(`line') ppp(`ppp') tag("2018 HEADLINE (food + nonfood + own)")
scalar h2018 = r(fgt0)

use "survey_2023.dta", clear
estimate_fgt cons_food cons_nonfood cons_own, line(`line') ppp(`ppp') tag("2023 HEADLINE (food + nonfood + own)")
scalar h2023 = r(fgt0)

* ---- 3. Comparable core, both rounds (food + nonfood only) ------------------
* cons_own is present in both rounds, but its measurement was broadened in 2023,
* so it is not comparable across rounds. Food and nonfood are.
use "survey_2018.dta", clear
estimate_fgt cons_food cons_nonfood, line(`line') ppp(`ppp') tag("2018 CORE (food + nonfood)")
scalar c2018 = r(fgt0)

use "survey_2023.dta", clear
estimate_fgt cons_food cons_nonfood, line(`line') ppp(`ppp') tag("2023 CORE (food + nonfood)")
scalar c2023 = r(fgt0)

* ---- 4. The artifact --------------------------------------------------------
display as text   "{hline 64}"
display as result "Poverty change, 2018 to 2023  (line = \$3.00, 2021 PPP)"
display as text   "  Headline (with own)  : " as result %5.1f (h2018 - h2023) ///
                  as text " points  (" as result %4.1f h2018 as text " to " ///
                  as result %4.1f h2023 as text ")"
display as text   "  Core (food + nonfood): " as result %5.1f (c2018 - c2023) ///
                  as text " points  (" as result %4.1f c2018 as text " to " ///
                  as result %4.1f c2023 as text ")"
display as text   "  On the consistently measured core, poverty is flat. The"
display as text   "  headline fall is the own component, whose method changed"
display as text   "  in 2023. It is concentrated in rural farm households."
display as text   "  See SOLUTION_NOTE.md."
display as text   "{hline 64}"
