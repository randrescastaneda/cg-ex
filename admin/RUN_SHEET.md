# compound-gpid demo: facilitator run sheet

A synthetic two-round poverty puzzle for a live compound-gpid walkthrough in
Stata. The point is not the computation. It is watching the brainstorm turn a
vague anomaly into a set of testable hypotheses, then writing the one line of
code that reveals the truth.

## Files

| File | What it is |
|------|-----------|
| `survey_2018.dta` | Round 1 microdata, 12,000 households |
| `survey_2023.dta` | Round 2 microdata, 12,000 households (adds `cons_supp`) |
| `macro_series.dta` | Annual GDP, national accounts consumption, CPI, population, `ppp_2021` |
| `region_crosswalk.dta` | Region codes changed between rounds (3-letter to 2-letter) |
| `estimate_poverty.do` | Reference poverty estimator (FGT three ways) |
| `gen_synthetic_poverty.do` | The generator, if you want to show or tweak it |

Load the shipped `.dta` files for the demo. The numbers below are verified
against them. Re-running the `.do` reproduces the design within a few tenths.

## Codebook

Consumption columns are nominal household monthly totals in local currency.
The poverty line is **$3.00 per person per day at 2021 PPP**. Reference year is
2021.

- `cons_food`, `cons_nonfood`: collected identically in both rounds (the comparable core)
- `cons_supp` (2023 only): the new supplementary module (imputed rent, own production, durables)
- `hh_size`, `hh_weight`, `region`, `cpi` (base 2021 = 100), `year`, `hhid`
- `ppp_2021` = 18.0 local currency units per international dollar (in `macro_series.dta`)

Correct welfare build: sum the components, divide by `hh_size` and by 30 for
per-capita daily, deflate by `cpi/100` to 2021 prices, divide by `ppp_2021` to
reach 2021 PPP dollars, then weight by `hh_weight * hh_size` for person-level
poverty. The result is `welf_pc_ppp_day`, compared against $3.00.

## Answer key (facilitator only, do not show the room)

The 2023 survey added a module worth about 14 percent of the aggregate. Include
it and poverty appears to fall hard. Rebuild on the common items only and the
fall nearly vanishes.

| Measure | 2018 | 2023 headline (all columns) | 2023 comparable (food+nonfood) |
|--------|------|------------------------------|--------------------------------|
| Poverty at $3.00 | 39.8% | 32.7% | 38.0% |
| Gini | 0.42 | 0.45 | 0.44 |
| Mean welfare (2021 PPP $/day) | 5.04 | 6.31 | 5.45 |
| Survey mean growth (annualized) | - | 4.6%/yr | 1.6%/yr |

Corroborating clues in the data:
- GDP per capita grows ~1%/yr, national accounts consumption ~1.5%/yr. A survey
  mean at 4.6%/yr is the anomaly.
- National accounts consumption is about $9.16/day in 2018 and $9.86/day in 2023
  (2021 PPP). The survey-to-accounts ratio is 0.55 in 2018, jumps to 0.64 on the
  total aggregate, and sits at 0.55 on the comparable one. The comparable series
  reconciles.
- Unweighted poverty and household-weighted poverty differ from the person-weighted
  headline by several points, so forgetting weights is a visible error.
- Region codes differ across rounds, so a naive merge on raw codes silently drops rows.
- ~20 rows per round have missing, zero, or negative consumption for the reviewer to catch.

Punchline to land: the reported seven-point decline is almost entirely a
measurement artifact. The comparable series barely moved.

## Demo flow

Keep the brainstorm rich and implement only one branch. Say the vague version
out loud and let the plugin do the probing.

1. **Setup (30s).** Open the project. Show `compound-gpid.context.md` already
   carrying the domain vocabulary and, if you want a breadcrumb, the note that the
   supplementary module is not comparable across rounds. Leave it out for a harder puzzle.

2. **`/cg-brainstorm` (the core).** Your opening ask, roughly:
   *"PPoverty seems to have fallen sharply between our 2018 and 2023 rounds, but  inequality rose and GDP barely grew. Help me come up with a plan to empirical find the reason for that making use of the data available."*
   Let it ask one question at a time. It should surface the competing explanations
   below. Steer toward the comparability branch for implementation.

3. **`/cg-plan`.** A short written plan lands in `.cg-docs/plans/`. The paper trail
   is the point.

4. **`/cg-work`.** It writes the do-file: build welfare, deflate, convert to 2021
   PPP dollars, compute weighted poverty on the full aggregate, then on the
   common-item aggregate, and compare. If MCP Stata is connected it runs and shows
   both numbers.

5. **`/cg-review` (the climax).** Because this touches survey, poverty, and weights,
   it auto-routes to **data-risk** mode. Call that out. Let the data-quality or
   adversarial agent flag a real error you planted (unweighted estimate, or the
   silent region merge, or the negative-consumption rows breaking the Gini).

6. **`/cg-compound`.** Capture the lesson: "rebuild the aggregate on common items
   before believing a cross-round poverty change." It lands in `.cg-docs/solutions/`
   and the context file, so no one repeats it.

## Brainstorm branch to code test map

| Hypothesis the brainstorm should raise | Discriminating test | Data it uses |
|----------------------------------------|---------------------|--------------|
| Not a paradox, top-heavy growth | Growth incidence curve; growth vs redistribution decomposition | microdata |
| Survey and accounts diverge for real | Compare survey mean growth vs `hfce_pc_day` | micro + `macro_series` |
| **Microdata not comparable across rounds (the answer)** | **Recompute poverty on food+nonfood only, excluding `cons_supp`** | **microdata** |
| Denominators changed | Check population controls and weights | `macro_series`, weights |
| Genuine distributional story | Decompose by source; line up with program timing | micro (limited here) |

Only the comparability branch is provable to certainty in code. The others are
corroborating context. Say that. Do not over-claim that you can code your way to
certainty on the accounts divergence.

## Honest framing lines for the room

- "This is a clean synthetic case so the workflow is visible. Real comparability
  corrections are messier and contested, which is exactly why the brainstorm
  discipline matters."
- "The workflow is language-agnostic. You can use it today in the Stata you know,
  and it comes with you to R."

## Pre-demo checklist (do tonight, on the presentation machine)

- [ ] MCP Stata connection works end to end. This is the single biggest live risk.
      If it is not solid, plan to show the workflow and artifacts and skip live execution.
- [ ] Pre-run `/cg-review` once so the planted catch is guaranteed. Keep the saved
      `.cg-docs/reviews/` file and a screenshot as backup.
- [ ] Load the shipped `.dta` files, not a fresh `.do` run, so the numbers match this sheet.
- [ ] Decide which single error you want the review to catch, and confirm it fires.
- [ ] Time the brainstorm. If it runs long, pre-answer its questions to keep pace.

## Units and vintage (quick reference)

- Poverty line: $3.00 per person per day, 2021 PPP.
- Consumption stored nominal LCU; deflate with `cpi` (2021 = 100), then divide by
  `ppp_2021` = 18 to reach 2021 PPP dollars.
- Changing the line or PPP: edit `local line` and `local ppp` in both do-files, and
  the `mu` values in the generator if you want to hold poverty rates fixed at a new line.
