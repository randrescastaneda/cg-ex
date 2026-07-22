---
date: 2026-07-21
title: "Poverty–Inequality Divergence Investigation (2018 vs 2023)"
status: decided
scope: "Standard"
chosen-approach: "All three approaches (A+B+C), sequential, under a two-phase strategy, split across multiple do-files"
tags: [poverty, inequality, growth-incidence, decomposition, subgroup-analysis, shapley, dfl, data-consistency]
---
<!-- Valid status values: decided, in-progress, abandoned -->

# Poverty–Inequality Divergence Investigation (2018 vs 2023)

## Context

Poverty fell sharply between the 2018 and 2023 survey rounds, while inequality
rose and GDP barely grew. This brainstorm explores how to empirically
investigate the cause, using only project-provided data
(`data/survey_2018.dta`, `data/survey_2023.dta`, `data/macro_series.dta`,
`data/region_crosswalk.dta`), per the project charter constraint.

## Requirements

- **Two-phase strategy**:
  1. **Phase 1 (analytical)**: test standard economic explanations for the
     simultaneous fall in poverty, rise in inequality, and weak GDP growth.
  2. **Phase 2 (data inconsistency)**: only pursued if Phase 1 fails to
     explain the pattern — comparability/measurement diagnostics (welfare
     aggregate changes, survey design/mode changes, weighting, price
     deflation, outliers).
- **Stop-criterion between phases** (set by assistant, user deferred):
  Phase 1 is "successful" if (a) survey-implied welfare growth is within
  ~1.5 percentage points/year of national-accounts growth (`gdp_pc_real` or
  `hfce_pc_real`), **and** (b) the growth–redistribution decomposition of the
  poverty change is internally consistent (growth + redistribution ≈ total
  change, no large unexplained residual). Otherwise, pivot to Phase 2.
- **No pre-supposed explanation** — start from a neutral/agnostic hypothesis
  set; all data needed is available in the project.
- **Constraint**: use only project-provided data — no external
  classifications or crosswalks. Verified: region codes differ between
  rounds (`str3` in 2018 vs `str1` in 2023) but `region_crosswalk.dta`
  already maps them, so subgroup analysis is feasible without external data.
- **Deliverable format**: multiple do-files, not a single monolithic file.
  A standalone reconciliation table (survey growth vs. macro growth, by
  component) should be produced for a non-technical audience.

## Approaches Considered

### Approach A: Growth Incidence + Datt–Ravallion Decomposition
Growth incidence curve (GIC) across the welfare distribution; decompose the
poverty change into growth/redistribution components; compare survey mean
growth to macro growth. Well-established, directly tests the stop-criterion.
Effort: Small–Medium.

### Approach B: Approach A + Sectoral/Compositional Analysis
Adds a breakdown by subgroup (region, using `region_crosswalk.dta` to
reconcile 2018/2023 region codes) to see if gains are concentrated in a way
that reconciles low aggregate GDP growth with household-level gains. Data
confirmed available without external sources. Effort: Medium.

### Approach C: Shapley Decomposition + DFL Counterfactual Reweighting
Formal Shapley decomposition plus DiNardo-Fortin-Lemieux counterfactual
reweighting (e.g., simulate 2023 distribution shape under 2018 conditions).
Most rigorous, but heaviest effort and highest risk of overfitting with only
two survey rounds. Effort: Large.

## Decision

**Implement all three approaches (A, B, C)**, run in sequence, all under the
Phase 1 "analytical explanation" umbrella, evaluated against the shared
stop-criterion before deciding whether Phase 2 is needed. The user explicitly
requested all three despite the assistant's initial recommendation to start
with A (+B) and hold C in reserve — no charter conflict was found in doing
so, since all three approaches use only project-provided data.

Additionally: outputs will be split across **multiple do-files** (not one
monolithic file), and a **standalone reconciliation table** will be produced
separately from the diagnostic do-file output.

Proposed do-file structure (to be created during `/cg-plan` / `/cg-work`,
not during this brainstorm, per file-permission rules):

| File | Purpose |
|---|---|
| `do/01_reconcile_survey_macro.do` | Survey-implied welfare growth vs. `gdp_pc_real`/`hfce_pc_real`; standalone reconciliation table |
| `do/02_growth_incidence_decomposition.do` | GIC + Datt–Ravallion growth/redistribution decomposition (Approach A) |
| `do/03_subgroup_breakdown.do` | Regional breakdown using `region_crosswalk.dta` (Approach B) |
| `do/04_shapley_dfl_counterfactual.do` | Shapley decomposition + DFL reweighting counterfactuals (Approach C) |
| `do/05_phase2_inconsistency_checks.do` | Conditional — only if stop-criterion fails; comparability/weighting/outlier diagnostics |
| `do/programs.do` | Extended (existing file) with any new reusable estimator programs |

## Next Steps

- Hand off to `/cg-plan` to turn this into a structured implementation plan
  (task breakdown per do-file, sequencing, acceptance criteria tied to the
  stop-criterion).
- During `/cg-plan` / `/cg-work`, verify `cons_supp` (2023-only variable) is
  handled explicitly wherever it affects welfare aggregate comparability —
  flagged during data exploration as a candidate comparability artifact,
  relevant to Phase 2 if triggered.
- Actual do-file creation is out of scope for the brainstorm step (file
  permissions restrict brainstorm to `.cg-docs/brainstorms/` only).
