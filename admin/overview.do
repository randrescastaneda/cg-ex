/*******************************************************************************
 project   : compound-gpid demo
 filename  : overview.do
 date      : 2026-07-27
 author    : GPID
 purpose   : Public overview of the two survey rounds. Builds the welfare
             aggregate, estimates poverty (FGT) and inequality (Gini, p90/p10),
             draws a growth incidence curve and the two distributions, and sets
             the survey against the national accounts, so the room can SEE the
             puzzle: poverty fell, inequality rose, and the economy barely grew.

             This is the setup, not the solution. It reports the aggregate only.
             It does not disaggregate by sector and does not separate the
             consumption components. Localizing and resolving the puzzle is the
             job of the workflow that follows.
 inputs    : survey_2018.dta, survey_2023.dta, macro_series.dta
 outputs   : fig_gic.png, fig_distribution.png
 units     : cons_* are nominal local currency, household monthly totals.
             Line is 3.00 per person per day at 2021 PPP.
             welfare = sum(cons_*) / hh_size / 30 / (cpi/100) / ppp
*******************************************************************************/

version 17
clear all
set more off
set linesize 90

local line 3.00
local ppp  18.0

local years 5
local hline 78


cwf default

cd "/Users/acastanedaa/Library/CloudStorage/OneDrive-WBG/Documents/temp/cg-ex/"
quietly pwd

// -----------------------------------------------------------------------------
// Program: compact section header for cleaner console output
// -----------------------------------------------------------------------------
capture program drop section_header
program define section_header
    syntax, TITLE(string)
    display _n as text "{hline `hline'}" _n ///
        as result "`title'" _n ///
        as text "{hline `hline'}"
end

*------------------------------------------------------------------------------
* Program: poverty and inequality on a person weighted welfare aggregate.
* Sums whatever consumption components exist (cons_*). Base Stata only.
*------------------------------------------------------------------------------
capture program drop pov_ineq
program define pov_ineq, rclass
    syntax varlist(numeric), LINE(real) PPP(real) TAG(string)
    quietly {
        preserve
        tempvar agg nmiss rmin welf pw poor gap gap2 cw cxw Lp Lx Lpl Lxl trap
        egen double `agg'   = rowtotal(`varlist')
        egen        `nmiss' = rowmiss(`varlist')
        egen double `rmin'  = rowmin(`varlist')
        gen  double `welf'  = `agg'/hh_size/30/(cpi/100)/`ppp'
        count if `nmiss'>0 | `rmin'<0 | `welf'<=0 | missing(`welf')
        local ndrop = r(N)
        drop if `nmiss'>0 | `rmin'<0 | `welf'<=0 | missing(`welf')
        local nvalid = _N
        gen double `pw'   = hh_weight*hh_size
        gen double `poor' = `welf' < `line'
        gen double `gap'  = max(0,(`line'-`welf')/`line')
        gen double `gap2' = `gap'^2
        svyset hhid [pw=`pw']
        svy: mean `poor' `gap' `gap2'
        local fgt0 = _b[`poor']*100
        local se0  = _se[`poor']*100
        local fgt1 = _b[`gap']*100
        local fgt2 = _b[`gap2']*100
        svy: mean `welf'
        local wmean = _b[`welf']

        // Gini via the weighted Lorenz trapezoid
        sort `welf'
        gen double `cw'  = sum(`pw')
        gen double `cxw' = sum(`pw'*`welf')
        local Tw  = `cw'[_N]
        local Txw = `cxw'[_N]
        gen double `Lp'  = `cw'/`Tw'
        gen double `Lx'  = `cxw'/`Txw'
        gen double `Lpl' = `Lp'[_n-1]
        gen double `Lxl' = `Lx'[_n-1]
        replace `Lpl' = 0 in 1
        replace `Lxl' = 0 in 1
        gen double `trap' = (`Lx'+`Lxl')*(`Lp'-`Lpl')
        summarize `trap'
        local gini = 1 - r(sum)
        _pctile `welf' [aw=`pw'], p(10 90)
        local p10 = r(r1)
        local p90 = r(r2)
        restore
    }

    display _n as text "{hline `hline'}" _n ///
        as result "POVERTY AND INEQUALITY: `tag'" _n ///
        as text "{hline `hline'}" _n ///
        as text "  valid households      : " as result %9.0fc `nvalid' ///
        as text "  (dropped " as result %9.0fc `ndrop' as text ")" _n ///
        as text "  mean welfare ($/day)  : " as result %8.3f `wmean' _n ///
        as text "  poverty FGT0 (%)      : " as result %8.2f `fgt0' ///
        as text "   se " as result %4.2f `se0' _n ///
        as text "  poverty gap FGT1 (%)  : " as result %8.2f `fgt1' _n ///
        as text "  severity FGT2 (%)     : " as result %8.2f `fgt2' _n ///
        as text "  Gini                  : " as result %8.3f `gini' _n ///
        as text "  p90/p10 ratio         : " as result %8.2f (`p90'/`p10')

    return scalar fgt0 = `fgt0'
    return scalar gini = `gini'
    return scalar mean = `wmean'
end

*------------------------------------------------------------------------------
* Program: build welfare in place (for graphs). Leaves welf and pw.
*------------------------------------------------------------------------------
capture program drop mkwelf
program define mkwelf
    syntax varlist(numeric), PPP(real)
    quietly {
        tempvar agg nmiss rmin
        egen double `agg'   = rowtotal(`varlist')
        egen        `nmiss' = rowmiss(`varlist')
        egen double `rmin'  = rowmin(`varlist')
        gen  double welf    = `agg'/hh_size/30/(cpi/100)/`ppp'
        drop if `nmiss'>0 | `rmin'<0 | welf<=0 | missing(welf)
        gen double pw = hh_weight*hh_size
    }
end

*------------------------------------------------------------------------------
* 1. What is in the data
*------------------------------------------------------------------------------
section_header, title("WHAT IS IN THE DATA")
use "data/survey_2018.dta", clear
frame copy default s18, replace
display as text "2018 round: " as result %9.0fc _N as text " households"
tabulate sector [aweight=hh_weight]

use "data/survey_2023.dta", clear
frame copy default s23, replace
display as text "2023 round: " as result %9.0fc _N as text " households"
tabulate sector [aweight=hh_weight]

*------------------------------------------------------------------------------
* 2. Poverty and inequality, both rounds
*------------------------------------------------------------------------------
qui frame s18 {
    noi pov_ineq cons_*, line(`line') ppp(`ppp') tag("2018")
    scalar p18=r(fgt0)
    scalar g18=r(gini)
    scalar m18=r(mean)
}

qui frame s23 {
    noi pov_ineq cons_*, line(`line') ppp(`ppp') tag("2023")
    scalar p23=r(fgt0)
    scalar g23=r(gini)
    scalar m23=r(mean)
}

*------------------------------------------------------------------------------
* 3. Growth incidence curve (anonymous): welfare growth by percentile
*------------------------------------------------------------------------------
quietly {
    foreach yr in 2018 2023 {
        use "data/survey_`yr'.dta", clear
        mkwelf cons_*, ppp(`ppp')
        pctile q = welf [aw=pw], nq(20)
        keep in 1/19
        keep q
        rename q q`yr'
        gen pctile = _n*5
        tempfile t`yr'
        save `t`yr''
    }

    use `t2018', clear
    merge 1:1 pctile using `t2023', nogenerate
    gen growth = ((q2023/q2018)^(1/`years')-1)*100
}

section_header, title("ANNUAL GROWTH BY PERCENTILE (%)")
list pctile growth, noobs clean

twoway (line growth pctile, lwidth(medthick) lcolor(navy)),                    ///
    yline(0, lcolor(gs10))                                                     ///
    ytitle("Annual growth (%)") xtitle("Percentile of welfare")               ///
    title("Growth incidence, 2018 to 2023", color(navy) size(medlarge))       ///
    subtitle("Growth looks ordinary at the aggregate", size(small))           ///
    graphregion(color(white)) plotregion(color(white))
quietly graph export "output/fig_gic.png", replace width(1400)

*------------------------------------------------------------------------------
* 4. The two distributions with the poverty line
*------------------------------------------------------------------------------
quietly {
    frame copy s18 s18t, replace
    frame copy s23 s23t, replace
    frame s18t {
        mkwelf cons_*, ppp(`ppp')
        keep welf pw
        gen year=2018
        tempfile dd
        save `dd'
    }
    frame s23t {
        mkwelf cons_*, ppp(`ppp')
        keep welf pw
        gen year=2023
        append using `dd'

        // log welfare for cleaner comparison
        gen lwelf = log(welf)
        kdensity lwelf [aw=pw] if year==2018, generate(x18 d18) nodraw
        kdensity lwelf [aw=pw] if year==2023, generate(x23 d23) nodraw

        twoway (line d18 x18, lwidth(medthick) lcolor(navy))                          ///
            (line d23 x23, lwidth(medthick) lcolor(dknavy) lpattern(dash)),           ///
            xline(`=ln(`line')', lcolor(cranberry))                                    ///
            xlabel(`=ln(1)' "1" `=ln(2)' "2" `=ln(3)' "3" `=ln(5)' "5" `=ln(10)' "10") ///
            ytitle("Density") xtitle("Welfare ($/day, 2021 PPP, log scale)")          ///
            legend(order(1 "2018" 2 "2023") ring(0) position(2) region(lstyle(none))) ///
            title("Distribution shifts right, mass crosses the line", color(navy) size(medlarge)) ///
            graphregion(color(white)) plotregion(color(white))
        quietly graph export "output/fig_distribution.png", replace width(1400)
    }
}

*------------------------------------------------------------------------------
* 5. The survey against the national accounts
*------------------------------------------------------------------------------
quietly {
    use "data/macro_series.dta", clear
    summarize gdp_pc_real  if year==2018, meanonly
    scalar gdp18=r(mean)
    summarize gdp_pc_real  if year==2023, meanonly
    scalar gdp23=r(mean)
    summarize hfce_pc_real if year==2018, meanonly
    scalar hf18=r(mean)
    summarize hfce_pc_real if year==2023, meanonly
    scalar hf23=r(mean)
    scalar g_survey = ((m23/m18)^(1/`years')-1)*100
    scalar g_gdp    = ((gdp23/gdp18)^(1/`years')-1)*100
    scalar g_hfce   = ((hf23/hf18)^(1/`years')-1)*100
}

*------------------------------------------------------------------------------
* 6. The picture
*------------------------------------------------------------------------------
display _n as text "{hline `hline'}" _n ///
    as result "THE PICTURE, 2018 to 2023   (line `line', 2021 PPP)" _n ///
    as text "{hline `hline'}" _n ///
    as text "  Poverty headcount     : " as result %5.1f p18 as text " to " as result %5.1f p23 as text "   (" as result %5.1f (p23-p18) as text " points)" _n ///
    as text "  Gini                  : " as result %5.3f g18 as text " to " as result %5.3f g23 as text "   (" as result %5.3f (g23-g18) as text ")" _n ///
    as text "  Survey mean growth    : " as result %5.1f g_survey as text " % per year" _n ///
    as text "  GDP per capita growth : " as result %5.1f g_gdp as text " % per year" _n ///
    as text "  Accounts consumption  : " as result %5.1f g_hfce as text " % per year" _n ///
    as text "{hline `hline'}" _n ///
    as text "  Poverty fell sharply. Inequality did not fall. The economy" _n ///
    as text "  grew about one percent a year, and the survey mean grew more" _n ///
    as text "  than twice as fast as the national accounts. Weak growth and" _n ///
    as text "  steady inequality do not usually cut poverty this much." _n ///
    as text "  Is the decline real and defensible enough to report?" _n ///
    as text "  Where did the decline come from?" _n ///
    as text "{hline `hline'}"
	
	
	
*------------------------------------------------------------------------------
* 7. Growth and poverty by sector  (the rural farm anomaly)
*    The aggregate looked ordinary. Split by sector and it does not.
*------------------------------------------------------------------------------
quietly {
    frame copy s18 _sec18, replace
    frame _sec18 {
        mkwelf cons_*, ppp(`ppp')
        gen byte poor = welf < `line'
        keep welf pw sector poor
        gen int year = 2018
        tempfile _secdd
        save `_secdd'
    }
    frame copy s23 _sec23, replace
    frame _sec23 {
        mkwelf cons_*, ppp(`ppp')
        gen byte poor = welf < `line'
        keep welf pw sector poor
        gen int year = 2023
        append using `_secdd'
        collapse (mean) meanw=welf pov=poor [aw=pw], by(sector year)
        reshape wide meanw pov, i(sector) j(year)
        gen g_mean   = ((meanw2023/meanw2018)^(1/`years')-1)*100
        gen pov2018p = pov2018*100
        gen pov2023p = pov2023*100
        gen d_pov    = pov2023p - pov2018p
        gsort g_mean
    }
}

section_header, title("GROWTH AND POVERTY BY SECTOR")
display as text ///
    "  sector            mean growth    poverty 2018   poverty 2023   change" _n ///
    "  {hline 70}"
qui frame _sec23 {
    forvalues i = 1/`=_N' {
        local s  = sector[`i']
        local gm = g_mean[`i']
        local a  = pov2018p[`i']
        local b  = pov2023p[`i']
        local d  = d_pov[`i']
        noi display as text "  " %-16s "`s'" ///
            as result %7.1f `gm' as text " %/yr" ///
            as result %11.1f `a' ///
            as result %13.1f `b' ///
            as result %11.1f `d'
    }
}
display as text "  {hline 70}" _n ///
    "  Rural farm welfare grew several times faster than any other sector," _n ///
    "  and its poverty collapsed while the others barely moved. One sector" _n ///
    "  carries almost the whole national decline." _n ///
    "  Is that real growth, or is it the measurement?"
