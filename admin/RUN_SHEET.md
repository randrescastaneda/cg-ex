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
  Collected identically in both rounds. This is the comparable core.
- `cons_own`: own production and imputed items, present in BOTH rounds. In 2023 the
  imputation method was broadened, mostly for rural farm households, which makes it
  not comparable across rounds. Nothing in the schema flags this. The tell is that
  its share of the aggregate roughly doubles for rural farm while the other sectors
  hold.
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
2. Rural farm growth against agricultural value added. Consumption grew about eight times
   faster than output. This is the moment the room feels the floor move.
3. If time allows, the growth incidence curve for rural farm (a flat, large jump)
   and a Datt Ravallion decomposition (a growth component the accounts cannot
   support). The regression counterfactual is the heaviest option and is best kept
   in reserve unless the brainstorm calls for it.

Phase 1 verdict: no economic channel explains the rural farm anomaly.

Phase 2, measurement. Only now look at the components. `cons_own` sits in both
rounds, so there is no missing variable to find. What gives it away is that its
share of the aggregate roughly doubles for rural farm and holds elsewhere.
Recompute on the core, food and nonfood, and the fall disappears. Close on the
comparability decision and the disclosure, not a bug fix.

Recommended workhorse for a 15 to 20 minute slot: poverty by sector plus the
agricultural output cross check, then the core rebuild. That trio alone lands the
whole argument. Treat the curve, the decomposition, and the regression as depth to
reach for if the room wants it.

## No schema shortcut

Both rounds carry the same variables, so no one can spot the problem by listing
columns or diffing schemas. `cons_own` looks innocuous in both years. The only way
in is to compute: its share of the aggregate by sector across years, poverty by
sector, the output cross check. That is deliberate. It forces the work rather than
rewarding a lucky glance, which is the habit the plugin is trying to build. If a
participant does suspect the own component early, good, but they still have to
prove it drives the headline, that it breaks comparability, and that the sector it
hits cannot have grown that fast.

## One line to leave them with

The workflow is language agnostic. Adopt it today in Stata, and it comes with you
to R.

## Answer key

In SOLUTION_NOTE.md. Headline 40.2 to 34.2, core 46.2 to 45.5 (flat). Rural farm
headline fall about 17 points, own share about 0.17 to 0.40, implied growth about
8 percent a year against 1 percent agricultural output. The data are synthetic and
deliberately
clean; tell the room so, because real corrections are messier and that is the
reason the discipline matters.
