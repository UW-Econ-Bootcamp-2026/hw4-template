# =============================================================================
# Homework 4 — Heterogeneous Agents, Discrete Choice, and SMM
# UW-Madison Computational Bootcamp, Summer 2026
# Name:
#
# Write your solutions in this file. See README.md for setup, submission, and
# the list of function names the grader looks for.
# Read the prompt in homework4.pdf (posted on the course website).
#
# To help with grading, please use these function signatures:
#
#   Q1 — the Aiyagari economy
#   initialize(; kwargs...)                     # returns (para, sols)
#   capital_demand(r, para)                     # the firm's K/L at rate r
#   wage(r, para)                               # the firm's wage at rate r
#   egm_step(para, sols)                        # one EGM iterate
#   solve_egm!(para, sols)                      # iterations; writes policies into sols
#   simulate_y_panel(para)                      # the income panel, drawn once
#   simulate_panel!(para, sols, y_panel)        # simulated asset cross-section
#   transition_matrix(para, sols)               # Young-lottery transition matrix
#   stationary_distribution!(para, sols)        # iterations; writes μ into sols
#   aggregate_savings(r, para, sols)            # A(r)
#   top_wealth_share(a, μ, p)                   # wealth share of the richest p
#   excess_demand(r, para, sols)                # aggregate_savings(r, para, sols) - capital_demand(r, para)
#   clear_market!(para, sols)                   # (r*, K*) and the solved (para, sols)
#   clear_market_damped!(para, sols; λ = 0.5)   # the same, by the damped K update
#
#   Q2 — the multinomial logit
#   load_choices(path)                          # (x, prices, chosen)
#   choice_probs(θ, p)                          # J+1 probabilities, OUTSIDE OPTION FIRST
#   neg_loglik(θ, data)                         # -log L
#   estimate_mlogit(data)                       # θ̂ = (β̂, α̂)
#
#   Q3 — SMM on your own model
#   data_moments(path)                                       # (K/Y, top-10% share, bottom-50% share)
#   model_moments(θ; shocks = nothing, kwargs...)            # the same three moments, at θ
#   smm_objective(θ, m_data, W; shocks = nothing, kwargs...) # the SMM criterion
#   estimate_smm(m_data, W; shocks = nothing, kwargs...)     # θ̂ = (β̂, γ̂)
#
# Everything else — the plots, the reporting, the Hessian and delta method in
# 2C — has no pinned name, so call those whatever you like.
#
# For Q1, build a @kwdef struct AiyagariParameters and a mutable struct
# AiyagariSolutions, and forward kwargs... into the parameters through
# initialize, the way CodeAlong6.jl and CodeAlong7.jl do — that is what lets
# Q1D change p_ue and Q3 change β or γ without editing the struct's defaults.
#
# The data files live in data/. Read them with a path relative to THIS file, so
# they resolve wherever the grader puts your repo:
#
#   const DATA_DIR = joinpath(@__DIR__, "data")
#   load_choices(joinpath(DATA_DIR, "choices.csv"))
# =============================================================================

using CSV, DataFrames, ForwardDiff, Interpolations, LinearAlgebra
using Optim, Plots, Random, Roots, Statistics

const DATA_DIR = joinpath(@__DIR__, "data")

# --- Your code below ---
