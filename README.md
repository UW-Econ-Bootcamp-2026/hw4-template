# Homework 4 — Heterogeneous Agents, Discrete Choice, and SMM

UW-Madison Computational Bootcamp · Summer 2026

**Julia 1.12** ([download](https://julialang.org/downloads/)). The pinned
`Manifest.toml` was resolved with 1.12.5 and grading runs on 1.12, so using 1.12
is what guarantees you're graded against the package versions you saw.

## Getting started

1. You've been added as a collaborator on your **personal private repo**,
   `hw4-<your-github-username>` (accept the emailed invite). Clone it:
   ```bash
   git clone https://github.com/uw-econ-bootcamp-2026/hw4-<your-github-username>.git
   cd hw4-<your-github-username>
   ```
2. Install the packages once: `julia> ]` then `activate .`, then `instantiate`.
3. Read the prompt (`homework4.pdf`, on the
   [course website](https://uw-econ-bootcamp-2026.github.io/homeworks.html)).
4. Write your answers in `homework4.jl`. Organize it however you like, but keep
   the exact function names and signatures below.

The two data files you need are already in `data/` — `choices.csv` for
Question 2 and `hw4_wealth.csv` for Question 3. Read them with a path relative
to the file (`joinpath(@__DIR__, "data", "choices.csv")`), not an absolute one.

## Required function names

| Q | Signature | Returns |
|---|-----------|---------|
| 1 | `initialize(; kwargs...)` | `(para, sols)`; `sols` is mutable and holds the policies, `μ`, and the prices `sols.r`, `sols.w` |
| 1 | `capital_demand(r, para)` | the firm's capital demand `K/L` at rate `r` |
| 1 | `wage(r, para)` | the firm's wage at rate `r` |
| 1 | `egm_step(para, sols)` | one EGM iterate (the updated consumption policy) |
| 1 | `solve_egm!(para, sols)` | iteration count; writes the policies into `sols` |
| 1 | `simulate_y_panel(para)` | the income panel, drawn once |
| 1 | `simulate_panel!(para, sols, y_panel)` | the simulated asset cross-section |
| 1 | `transition_matrix(para, sols)` | the Young-lottery transition matrix |
| 1 | `stationary_distribution!(para, sols)` | iteration count; writes `μ` into `sols` |
| 1 | `aggregate_savings(r, para, sols)` | `A(r)` |
| 1 | `top_wealth_share(a, μ, p)` | share of total wealth held by the richest `p` |
| 1 | `excess_demand(r, para, sols)` | `aggregate_savings(r, para, sols) - capital_demand(r, para)` |
| 1 | `clear_market!(para, sols)` | `(r*, K*)` and the solved `(para, sols)` |
| 1 | `clear_market_damped!(para, sols; λ = 0.5)` | the same, by the damped `K` update |
| 2 | `load_choices(path)` | `(x, prices, chosen)` — length `J`, `N × J`, index in `0:J` |
| 2 | `choice_probs(θ, p)` | the `J+1` probabilities for one consumer, **outside option first** |
| 2 | `neg_loglik(θ, data)` | `-log L` |
| 2 | `estimate_mlogit(data)` | `θ̂ = (β̂, α̂)` |
| 3 | `data_moments(path)` | `(K/Y, top-10% share, bottom-50% share)` from the raw wealth cross-section |
| 3 | `model_moments(θ; shocks = nothing, kwargs...)` | the same three moments, solved at `θ` |
| 3 | `smm_objective(θ, m_data, W; shocks = nothing, kwargs...)` | the SMM criterion |
| 3 | `estimate_smm(m_data, W; shocks = nothing, kwargs...)` | `θ̂ = (β̂, γ̂)` |

Anything else — your plots, the reporting code, the Question 1D and 3D
re-solves, the Hessian and delta method in 2C — has no pinned name.

For Question 1, build a `@kwdef struct AiyagariParameters` and a `mutable struct
AiyagariSolutions` and forward `kwargs...` into the parameters through
`initialize`, the way `CodeAlong6.jl` and `CodeAlong7.jl` do. That is what lets
Question 1D change `p_ue` and Question 3 change `β` or `γ` without editing the
struct's defaults. Functions that return several things are graded on the ones
listed above, so returning extras alongside them is fine.

## Check your work locally

```bash
julia --project=. test/runtests.jl
```

These **smoke tests** check that your functions exist with the right names and
signatures — not that your answers are correct. Passing them catches the #1
autograder failure. They take a few seconds — they run your EGM solver at its
defaults, but the expensive pieces are only checked by name.

## Submitting

```bash
git add -A
git commit -m "Submit homework 4"
git push
```

Pushing submits your work — your latest pushed commit is what gets graded.
Homework 4 is due Wednesday, August 26. Push as many times as you like before
then; the automated reports are a first pass, and your grade is issued by hand
afterwards.
