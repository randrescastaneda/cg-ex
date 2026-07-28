# compound-gpid demo: the answer the workflow should reach

Facilitator only. This is where a correct brainstorm, plan, work, and review pass
should land, and the reasoning it should surface on the way. Do not show the room.
The design goal this time: the answer is not reachable by armchair reasoning. It
only appears once the diagnostics are actually computed.

## What the room is handed

The headline, at the $3.00 line in 2021 PPP:

- Poverty falls from about 40 to 34 percent.
- The Gini edges up, about 0.42 to 0.43.
- GDP per capita grew about 1 percent a year. Household consumption in the
  national accounts grew about 1.5 percent a year.
- The survey mean grew about 3.1 percent a year.

On its face this looks like ordinary, mildly unequal growth that happened to cut
poverty. That reading is the trap.

## The answer

The entire headline decline is a measurement artifact, and it is concentrated in
one sector. The own production and imputed component, `cons_own`, is collected in
both rounds, but in 2023 its measurement was broadened (wider imputation of own
production and home consumption) and that change lands almost entirely on rural
farm households. Their measured welfare jumps with no real change in living
standards, and because rural farm households sit around the poverty line, the jump
pushes a large share of them across it.

The schema is identical across rounds, so nothing distinguishes 2018 from 2023 by
inspection. The tell is in the numbers: `cons_own`'s share of the aggregate holds
steady for urban and rural nonfarm but roughly doubles for rural farm, from about
0.17 to 0.40. Rebuild on the consistently measured core (food and nonfood only)
and the decline vanishes: core poverty is flat, about 46 to 46. Real poverty did
not fall. Report the core based series, disclose that the own component is not
comparable, and do not headline the 34 percent figure.

## Why this cannot be solved at the planning stage

The old version leaked the answer because the survey mean raced far ahead of the
national accounts, which any economist reads as a measurement flag without running
code. Here the survey mean grows a plausible 3.1 percent, close enough to the
accounts that it is not a giveaway. And there is a genuine competing story that
fits the headline: growth that is mildly pro poor at the bottom and top heavy at
the top would produce falling poverty with rising inequality on weak GDP. You
cannot tell that story apart from a measurement artifact by reasoning. You have to
compute.

## Phase 1: test the standard economic explanations

The natural hypothesis is real, broad based growth, most likely led by agriculture
since the rural farm sector is poorest and moved most. Phase 1 tests it and finds
it cannot be true. Each test below needs the microdata or the sectoral accounts,
not intuition.

| Diagnostic | What it shows here | Why that is a problem |
|-----------|--------------------|------------------------|
| Growth incidence curve, overall | Mild, slightly top heavy growth. Unremarkable. | Hides the artifact at the aggregate. This is why the decomposition has to go deeper. |
| Sectoral decomposition of the poverty change | Almost the entire fall is within the rural farm sector: roughly 17 to 18 points there, against 1 point or less in urban and rural nonfarm. | A poverty collapse in one sector, with no population shift, demands a sector specific cause. |
| Sectoral cross check against national accounts | Rural farm measured welfare grew about 8 percent a year. Agricultural value added grew about 1 percent a year. | Consumption in a sector cannot outrun that sector's output by eight to one. This is the kill shot. |
| Growth incidence curve, rural farm only | A near uniform 35 percent jump across the whole sector distribution over five years. | Real growth is never that flat and that large at once. It looks like a level shift added to everyone, which is exactly what it is. |
| Datt Ravallion decomposition | The fall is attributed almost entirely to a growth component of about minus 6 points, with redistribution mildly adverse. | The implied growth is far larger than GDP or the consumption aggregate in the accounts can justify. The growth that the decomposition needs did not happen. |
| Regression counterfactual | Model welfare on education, household size, sector, and region on 2018, then predict 2023. A large residual survives, positive and concentrated in rural farm and negative elsewhere, a gap of roughly 0.3 log points. | No observable characteristic or return explains the rural farm jump. The unexplained residual is the artifact. |

Phase 1 conclusion: no economic channel accounts for the rural farm anomaly. The
growth it would require is ruled out by the sectoral accounts, and no covariate
explains it. That failure is the trigger for Phase 2.

## Phase 2: measurement diagnostics

Only now does the analyst turn to the components. `cons_own` is in both rounds, so
there is no missing variable to spot. What gives it away is its behavior: its share
of the aggregate is flat for urban and rural nonfarm but roughly doubles for rural
farm between 2018 and 2023. Recompute poverty on the core (food and nonfood) only:

- Rural farm poverty reverts toward its 2018 level.
- Overall poverty on the core is flat, about 46 to 46.
- The rural farm growth incidence curve flattens, the sectoral decomposition
  reconciles with agricultural output, and the regression residual collapses.

The correct handling is a comparability decision, not a bug fix. Broadening the own
production imputation is a legitimate improvement to the aggregate. The error is
comparing a 2023 aggregate built one way against a 2018 aggregate built another.
Make them comparable, either by holding `cons_own` to the 2018 method or by
imputing the broader method back onto 2018, and report the like for like series
with the break disclosed.

## What good review should catch

- A growth incidence curve or poverty estimate computed without the person weight
  (`hh_weight` times `hh_size`).
- Welfare compared across years without deflating by `cpi` and converting at
  `ppp_2021`.
- The region code change across rounds (letters in 2023, three letter codes in
  2018) silently dropping households on a naive merge.
- Zero and negative consumption rows left in before the Gini and the curves.
- Declaring victory at Phase 1 on the sectoral result alone, without the national
  accounts cross check that makes the real versus artifact call.

## The numbers, for reference

| Series | Poverty 2018 | Poverty 2023 | Gini 2018 | Gini 2023 |
|--------|-------------|-------------|-----------|-----------|
| Headline (food + nonfood + own) | 40.2 | 34.2 | 0.420 | 0.429 |
| Core (food + nonfood) | 46.2 | 45.5 | 0.427 | 0.451 |

The core level is higher than the headline because it strips the own component
from both rounds. What matters is the change: the headline falls about 6 points,
the core is flat. Rural farm headline fall about 17 points. Urban and rural nonfarm
about 1 point or less. Rural farm own share moves from about 0.17 to 0.40 while the
other sectors hold. Rural farm implied growth about 7.8 percent a year against
agricultural value added
of about 1 percent. These are synthetic and deliberately clean. Say so to the room:
real comparability corrections are messier, which is exactly why the workflow
discipline matters.
