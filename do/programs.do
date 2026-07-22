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
