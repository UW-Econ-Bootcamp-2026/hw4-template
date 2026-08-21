# Local self-check for Homework 4.
#
#   julia --project=. test/runtests.jl
#
# These are SMOKE tests: they only check that each required function exists with
# the right name and signature and returns the right kind of value. They do NOT
# check that your answers are correct — that's what the instructor's grader
# does. But passing these catches the #1 mistake: a misnamed or mis-shaped
# function the autograder can't find. Run this before you push.
#
# Expect a few seconds. The Question 1 checks call your EGM solver at its
# defaults; the expensive pieces — the panel, the distribution, market clearing,
# and all of Question 3 — are only checked for their names and argument counts,
# because running an equilibrium (let alone an SMM estimation) takes far too
# long for a pre-push check.

using Test

ENV["GKSwstype"] = "100"   # don't pop open plot windows during the check

include(joinpath(@__DIR__, "..", "homework4.jl"))

# Several functions may return the answer alone or the answer plus extras.
# Both are accepted — unwrap here so the check doesn't care which you chose.
first_of(out) = (out isa Tuple || out isa NamedTuple) ? first(out) : out

# Does a function of this name take this many positional arguments? Used for
# the solvers that are too slow to actually run here.
takes(f, n) = any(m -> m.nargs - 1 == n || m.isva, methods(f))

const CHOICES = joinpath(@__DIR__, "..", "data", "choices.csv")
const WEALTH = joinpath(@__DIR__, "..", "data", "hw4_wealth.csv")

@testset "HW4 smoke tests — names & signatures" begin

    @testset "data files are where they should be" begin
        # If either of these fails you've moved or deleted a file the grader
        # reads from your repo. Both ship with the template.
        @test isfile(CHOICES)
        @test isfile(WEALTH)
    end

    @testset "Q1A initialize / capital_demand / wage / EGM" begin
        @test isdefined(Main, :initialize)
        out = initialize()
        @test length(out) == 2                       # (para, sols)
        para, sols = out[1], out[2]

        # The prompt pins these two field names: the operators read prices from
        # sols.r and sols.w, and AiyagariSolutions is mutable so the solvers can
        # write into it.
        @test hasproperty(sols, :r)
        @test hasproperty(sols, :w)
        @test ismutable(sols)
        @test hasproperty(sols, :μ) || hasproperty(sols, :mu)

        @test isdefined(Main, :capital_demand)
        @test isdefined(Main, :wage)
        # Both are called with a rate and the parameters — params are decided
        # once, in initialize, not re-passed as kwargs here.
        @test capital_demand(0.03, para) isa Real
        @test wage(0.03, para) isa Real
        @test capital_demand(0.03, para) > 0
        @test wage(0.03, para) > 0
        # Capital demand slopes DOWN in r — a sign slip here quietly breaks
        # market clearing in part C.
        @test capital_demand(0.05, para) < capital_demand(0.01, para)

        # Set prices the way part C's outer loop does, then run one EGM step and
        # the solver to convergence.
        sols.r = 0.03
        sols.w = wage(0.03, para)

        @test isdefined(Main, :egm_step)
        step = egm_step(para, sols)
        @test step !== nothing
        if step isa AbstractMatrix
            @test size(step, 2) == 2                 # employed and unemployed
        end

        @test isdefined(Main, :solve_egm!)
        @test solve_egm!(para, sols) !== nothing
    end

    @testset "Q1B distribution / shares" begin
        for f in (:simulate_y_panel, :simulate_panel!, :transition_matrix,
                  :stationary_distribution!, :aggregate_savings)
            @test isdefined(Main, f)
        end
        @test takes(simulate_y_panel, 1)             # (para)
        @test takes(simulate_panel!, 3)              # (para, sols, y_panel)
        @test takes(transition_matrix, 2)            # (para, sols)
        @test takes(stationary_distribution!, 2)     # (para, sols)
        @test takes(aggregate_savings, 3)            # (r, para, sols)

        @test isdefined(Main, :top_wealth_share)
        # A toy distribution, so this tests the signature and the orientation of
        # your answer, not your model. Two definitional checks: the richest 100%
        # of households hold all the wealth, and the richest 0% hold none.
        a = [0.0, 1.0, 2.0, 7.0]
        μ = [0.25, 0.25, 0.25, 0.25]
        @test top_wealth_share(a, μ, 1.0) ≈ 1.0 atol = 1e-8
        @test top_wealth_share(a, μ, 0.0) ≈ 0.0 atol = 1e-8
        s = top_wealth_share(a, μ, 0.5)
        @test s isa Real && 0 <= s <= 1
        # The top half must hold at least half the wealth. If this fails you've
        # computed the BOTTOM share — the prompt gets that one as 1 - this.
        @test s >= 0.5
    end

    @testset "Q1C market clearing" begin
        for f in (:excess_demand, :clear_market!, :clear_market_damped!)
            @test isdefined(Main, f)
        end
        @test takes(excess_demand, 3)                # (r, para, sols)
        @test takes(clear_market!, 2)                # (para, sols)
        @test takes(clear_market_damped!, 2)         # (para, sols; λ = 0.5)
        # λ has to exist as a keyword — the prompt names it.
        @test any(m -> :λ in Base.kwarg_decl(m), methods(clear_market_damped!))
    end

    @testset "Q2 load_choices / choice_probs / neg_loglik / estimate_mlogit" begin
        @test isdefined(Main, :load_choices)
        data = load_choices(CHOICES)
        @test length(data) == 3                      # (x, prices, chosen)
        x, prices, chosen = data[1], data[2], data[3]
        @test length(collect(x)) == 4                # J = 4 products
        @test size(prices) == (2000, 4)              # N × J
        @test length(collect(chosen)) == 2000
        # The chosen index is 0 for the outside option, 1:J otherwise.
        @test all(j -> 0 <= j <= 4, collect(chosen))
        @test any(==(0), collect(chosen))            # somebody buys nothing

        @test isdefined(Main, :choice_probs)
        θ = [1.5, 1.0]                               # the truth the data were simulated at
        p = collect(prices[1, :])
        probs = collect(choice_probs(θ, p))
        @test length(probs) == 5                     # J + 1, outside option included
        @test all(≥(0), probs)
        @test sum(probs) ≈ 1.0 atol = 1e-10

        @test isdefined(Main, :neg_loglik)
        nll = first_of(neg_loglik(θ, data))
        @test nll isa Real && isfinite(nll)
        @test nll > 0                                # it's MINUS the log likelihood

        @test isdefined(Main, :estimate_mlogit)
        @test takes(estimate_mlogit, 1)              # (data)
    end

    @testset "Q3 SMM" begin
        @test isdefined(Main, :data_moments)
        m_data = data_moments(WEALTH)
        @test length(collect(m_data)) == 3           # K/Y, top-10%, bottom-50%
        @test all(isfinite, collect(m_data))

        for f in (:model_moments, :smm_objective, :estimate_smm)
            @test isdefined(Main, f)
        end
        # Running any of these means solving the model, so only the names and
        # argument counts are checked here.
        @test takes(model_moments, 1)                # (θ; shocks, kwargs...)
        @test takes(smm_objective, 3)                # (θ, m_data, W; shocks, kwargs...)
        @test takes(estimate_smm, 2)                 # (m_data, W; shocks, kwargs...)
        for f in (model_moments, smm_objective, estimate_smm)
            @test any(m -> :shocks in Base.kwarg_decl(m), methods(f))
        end
    end

end
