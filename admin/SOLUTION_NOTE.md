# compound-gpid demo: the answer the workflow should reach

Facilitator only. This is where a correct brainstorm, plan, work, and review pass
should land, and the reasoning it should surface on the way. Do not show the room.
The design goal this time: the answer is not reachable by armchair reasoning. It
only appears once the diagnostics are actually computed.

## What the room is handed

The headline, at the $3.00 line in 2021 PPP:

- Poverty falls from about 40 to 33 percent.
- The Gini rises from about 0.42 to 0.44.
- GDP per capita grew about 1 percent a year. Household consumption in the
  national accounts grew about 1.5 percent a year.
- The survey mean grew about 3.3 percent a year.

On its face this looks like ordinary, mildly unequal growth that happened to cut
poverty. That reading is the trap.

## The answer

The entire headline decline is a measurement artifact, and it is concentrated in
one sector. The 2023 round added a supplementary consumption module (own
production and imputed items) that mostly affects rural farm households. Their
measured welfare jumps with no real change in living standards, and because rural
farm households sit around the poverty line, the jump pushes a large share of them
across it.

Rebuild the aggregate on the items collected identically in both rounds and the
decline vanishes: comparable poverty is essentially flat, about 40 to 40. Real
poverty did not fall. Report the comparable series, disclose the break in the
aggregate, and do not headline the 33 percent figure.

## Why this cannot be solved at the planning stage

The old version leaked the answer because the survey mean raced far ahead of the
national accounts, which any economist reads as a measurement flag without running
code. Here the survey mean grows a plausible 3.3 percent, close enough to the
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
| Sectoral cross check against national accounts | Rural farm measured welfare grew about 6 to 7 percent a year. Agricultural value added grew about 1 percent a year. | Consumption in a sector cannot outrun that sector's output by six to one. This is the kill shot. |
| Growth incidence curve, rural farm only | A near uniform 35 percent jump across the whole sector distribution over five years. | Real growth is never that flat and that large at once. It looks like a level shift added to everyone, which is exactly what it is. |
| Datt Ravallion decomposition | The fall is attributed almost entirely to a growth component of about minus 7.5 points, with redistribution mildly adverse. | The implied growth is far larger than GDP or the consumption aggregate in the accounts can justify. The growth that the decomposition needs did not happen. |
| Regression counterfactual | Model welfare on education, household size, sector, and region on 2018, then predict 2023. A large residual survives, positive and concentrated in rural farm and negative elsewhere, a gap of roughly 0.2 to 0.25 log points. | No observable characteristic or return explains the rural farm jump. The unexplained residual is the artifact. |

Phase 1 conclusion: no economic channel accounts for the rural farm anomaly. The
growth it would require is ruled out by the sectoral accounts, and no covariate
explains it. That failure is the trigger for Phase 2.

## Phase 2: measurement diagnostics

Only now does the analyst turn to the survey itself. Comparing the 2023 and 2018
instruments shows 2023 carries an extra component, `cons_supp`, absent in 2018 and
concentrated in rural farm households. Recompute poverty on the common items only:

- Rural farm poverty reverts from 41 back to about 56 percent, close to 2018.
- Overall poverty is flat, about 40 to 40.
- The rural farm growth incidence curve flattens, the sectoral decomposition
  reconciles with agricultural output, and the regression residual collapses.

The correct handling is a comparability decision, not a bug fix. Adding own
production and imputed items is a legitimate improvement to the aggregate. The
error would be comparing a 2023 aggregate that includes it against a 2018
aggregate that does not. Make them comparable, either by restricting both rounds
to the common module or by imputing the module back onto 2018, and report the like
for like series with the break disclosed.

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
| Headline (all items) | 39.7 | 33.4 | 0.421 | 0.437 |
| Comparable (common items) | 39.7 | 39.8 | 0.421 | 0.459 |

Rural farm headline fall about 17.5 points. Urban and rural nonfarm about 1 point.
Rural farm implied growth about 6.6 percent a year against agricultural value added
of about 1 percent. These are synthetic and deliberately clean. Say so to the room:
real comparability corrections are messier, which is exactly why the workflow
discipline matters.
