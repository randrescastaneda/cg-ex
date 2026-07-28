# compound-gpid demo run sheet

Facilitator working copy. The synthetic scenario is a poverty puzzle that looks
like ordinary growth but hides a measurement artifact detectable only by
computation. Full answer key is in SOLUTION_NOTE.md. Keep both to yourself.

## Files

Shipped data and scripts, all in this folder:

- `survey_2018.dta`, `survey_2023.dta`: the two survey rounds.
- `macro_series.dta`: national accounts, including sectoral value added.
- `region_crosswalk.dta`: maps the 2018 and 2023 region codes.
- `estimate_poverty.do`: reference headline and comparable poverty estimator.
- `gen_synthetic_poverty.py`: the canonical generator, provenance only. It writes
  the data and prints the full diagnostic verification. Not needed for the demo.

## Codebook

Survey files (one row per household):

- `hhid`, `year`, `region`: identifier, round, region code. Region codes differ by
  round on purpose (2018 uses NOR, SOU, and so on; 2023 uses N, S, and so on). Use
  `region_crosswalk.dta` to join.
- `sector`: urban, rural_nonag, rural_ag. The artifact lives almost entirely in
  rural_ag.
- `educ_years`: years of education of the head. A real covariate for the
  regression counterfactual.
- `hh_size`, `hh_weight`: household size and sampling weight. Person weight is
  `hh_weight` times `hh_size`.
- `cons_food`, `cons_nonfood`: nominal local currency, monthly household totals.
  Collected identically in both rounds. These are the common items.
- `cons_supp`: present in 2023 only. The supplementary module (own production and
  imputed items). This is the non comparable component.
- `cpi`: price index, 2021 equals 100. 2018 is 86.38, 2023 is 110.25.

macro_series.dta: `gdp_pc_real`, `hfce_pc_real`, `va_agriculture_real`,
`va_nonag_real` (all indexed to 2021 equals 100), `hfce_pc_day` (accounts
consumption in 2021 PPP dollars per day), `cpi`, `ppp_2021` (18.0), `pop_index`.
Agricultural value added grows about 1 percent a year. That number is the cross
check that makes the rural farm poverty collapse impossible.

Welfare recipe: sum the consumption components, divide by `hh_size`, by 30, by
`cpi`/100, and by `ppp_2021`. Line is 3.00 per person per day.

## Before you present

The single largest risk is the Stata connection, not the statistics. Test the full
path on the presentation machine ahead of time: VS Code or Positron, Copilot, and
the MCP Stata bridge running a real command end to end. Load the shipped `.dta`
directly. Do not run the generator live. Have screenshots of the key diagnostics as
a fallback in case the bridge stalls.

## The flow

Frame the puzzle with the headline only: poverty down about 7 points, inequality
up, GDP about 1 percent a year. Ask the room what they would conclude. Most will
accept it as pro poor growth. That is the hook.

Then run the loop. The investigation is built to take two passes, which is the
whole point: the plan and work phases have real work to do, and review has real
errors to catch.

Phase 1, economic explanations. The plan proposes testing whether the fall is real
and broad based. The work phase computes, in rough order of payoff:

1. Poverty by sector. Rural farm carries essentially the whole fall.
2. Rural farm growth against agricultural value added. Consumption grew six times
   faster than output. This is the moment the room feels the floor move.
3. If time allows, the growth incidence curve for rural farm (a flat, large jump)
   and a Datt Ravallion decomposition (a growth component the accounts cannot
   support). The regression counterfactual is the heaviest option and is best kept
   in reserve unless the brainstorm calls for it.

Phase 1 verdict: no economic channel explains the rural farm anomaly.

Phase 2, measurement. Only now compare the instruments, find `cons_supp` in 2023,
and recompute on common items. The fall disappears. Close on the comparability
decision and the disclosure, not a bug fix.

Recommended workhorse for a 15 to 20 minute slot: poverty by sector plus the
agricultural output cross check, then the common items rebuild. That trio alone
lands the whole argument. Treat the curve, the decomposition, and the regression
as depth to reach for if the room wants it.

## Watch for the shortcut

A sharp participant may notice that 2023 has an extra column and jump to the
answer. That is fine, and you can turn it into the lesson: seeing the column is not
proof. They still have to show it drives the headline, that it breaks
comparability, and that the sector it hits cannot have grown that fast. The
diagnostics are what turn a hunch into a defensible correction. That is the habit
the plugin is trying to build.

## One line to leave them with

The workflow is language agnostic. Adopt it today in Stata, and it comes with you
to R.

## Answer key

In SOLUTION_NOTE.md. Headline 39.7 to 33.4, comparable 39.7 to 39.8 (flat). Rural
farm headline fall about 17.5 points, implied growth about 6.6 percent a year
against 1 percent agricultural output. The data are synthetic and deliberately
clean; tell the room so, because real corrections are messier and that is the
reason the discipline matters.
