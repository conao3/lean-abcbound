<p align="center">
  <img src="docs/assets/banner.png" alt="abcbound: the abc conjecture, stated in Lean 4 against Mathlib" width="880">
</p>

<p align="center"><strong>The abc conjecture, stated in Lean 4 against Mathlib, with checks on what the statement says</strong></p>

<p align="center">
  <a href="https://github.com/conao3/lean-abcbound/actions/workflows/ci.yml"><img src="https://github.com/conao3/lean-abcbound/actions/workflows/ci.yml/badge.svg?branch=master" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/conao3/lean-abcbound" alt="License: Apache-2.0"></a>
  <a href="lean-toolchain"><img src="https://img.shields.io/badge/Lean-v4.35.0-blue" alt="Lean v4.35.0"></a>
  <a href="https://github.com/conao3/lean-abcbound/stargazers"><img src="https://img.shields.io/github/stars/conao3/lean-abcbound?style=flat" alt="GitHub stars"></a>
</p>

<p align="center">
  <a href="#status">Status</a> |
  <a href="#the-statement">Statement</a> |
  <a href="#usage">Usage</a> |
  <a href="#checked-results">Checked results</a> |
  <a href="docs/roadmap.md">Roadmap</a> |
  <a href="#commands">Commands</a>
</p>

# abcbound

abcbound states the abc conjecture of Masser and Oesterlé in Lean 4 against Mathlib. It also collects theorems that check the statement says what we intend.

The name pairs `abc` with `bound`, referring directly to the inequality bound stated by the conjecture rather than claiming a completed proof.

## Status

`Abcbound.ABCConjecture` is a `Prop`, and the conjecture is still open. The goal of this repository is a proof of it. We'll count the goal as reached when the library contains a theorem `Abcbound.abc : Abcbound.ABCConjecture` and its `#print axioms` output lists `propext`, `Classical.choice`, and `Quot.sound` only.

## The statement

`Abcbound/Statement.lean` imports Mathlib alone.

```lean
def rad (n : ℕ) : ℕ := ∏ p ∈ n.primeFactors, p

def ABCConjecture : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ K : ℝ, ∀ a b c : ℕ, 0 < a → 0 < b → a.Coprime b → a + b = c →
    (c : ℝ) < K * (rad (a * b * c) : ℝ) ^ (1 + ε)
```

This is the constant form of the conjecture. Unlike `abc.variants.lt_constant_mul` in [google-deepmind/formal-conjectures](https://github.com/google-deepmind/formal-conjectures/blob/main/FormalConjectures/Wikipedia/ABC.lean), which assumes `0 < c` and `{a, b, c}` pairwise coprime, `ABCConjecture` states the hypotheses as `0 < a`, `0 < b`, and `a.Coprime b`; `abcConjecture_iff_pairwise` in `Abcbound/Equivalent.lean` proves that the two formulations are equivalent.

## Usage

Add `abcbound` to `lakefile.toml` with a Lean toolchain matching `lean-toolchain` (`v4.35.0`):

```toml
[[require]]
name = "abcbound"
git = "https://github.com/conao3/lean-abcbound"
rev = "master"
```

Import `Abcbound.Statement` when you want only `Abcbound.rad` and `Abcbound.ABCConjecture` over Mathlib alone, or import `Abcbound` for the full set of radical lemmas, sanity checks, and equivalence theorems:

```lean
import Abcbound.Statement
-- or: import Abcbound
```

## Checked results

- `Abcbound/Sanity.lean`: values of `rad` on concrete inputs (`rad_one`, `rad_twelve`, `rad_one_mul_eight_mul_nine`), powers of two (`rad_two_pow`), and `not_bound_without_coprime`. That theorem shows the bound fails once you drop the coprimality hypothesis, with `2 ^ n + 2 ^ n = 2 ^ (n + 1)` as the witness.
- `Abcbound/Radical.lean`: agreement with Mathlib's `UniqueFactorizationMonoid.radical` on `ℕ` (`rad_eq_radical`), boundary and prime values (`rad_zero`, `rad_prime`), positivity and thresholds (`rad_pos`, `one_le_rad_cast`, `one_lt_rad_iff`), divisibility and the upper bound (`rad_dvd`, `rad_le`), and multiplication for coprime factors (`rad_mul`, `rad_mul_mul_add`).
- `Abcbound/Equivalent.lean`: `pairwise_coprime_iff`, `abcConjecture_iff_pairwise`, `abcConjecture_of_finite`, `finite_of_abcConjecture`, and `abcConjecture_iff_finite`. `abcConjecture_iff_pairwise` connects `ABCConjecture` to the formulation with `0 < c` and `{a, b, c}` pairwise coprime (`ABCConjecturePairwise`), and `abcConjecture_iff_finite` connects it to the form where, for every `ε > 0`, finitely many coprime triples satisfy `rad (a * b * c) ^ (1 + ε) < c` (`ABCConjectureFinite`).
- `Abcbound/Quality.lean`: `abcQuality a b c` is `log c / log (rad (a * b * c))`. For positive summands with `a + b = c`, `lt_abcQuality_iff` proves that the quality exceeds `q` exactly when `rad (a * b * c) ^ q < c`. The resulting quality finiteness statement (`ABCConjectureQuality`) is equivalent to the other forms (`abcConjectureFinite_iff_quality`, `abcConjecture_iff_quality`); the equivalence does not prove either statement.

`audit.expected` records the axioms each of these theorems depends on.

## Where to continue

[docs/roadmap.md](docs/roadmap.md) lists the next steps inside this repository. It also gives the starting point of each stage of the route through inter-universal Teichmüller theory.

## Commands

```console
$ nix develop --command make check
```

`make check` checks flake formatting and obtains the prebuilt Mathlib cache. It then runs `make check-local`, which validates source hygiene and version alignment (`make check-source`), builds the library with warnings treated as errors, replays the compiled `Abcbound` module in `leanchecker`, checks the library, audit, and examples with leankeel, validates the axiom audit against the allowed Lean axioms and `audit.expected`, and type-checks the public API examples in `Test.lean`. With Mathlib and Lean already available, run `make check-local` directly to skip the cache download and Nix formatting check. `make check-kernel-fresh` replays `Abcbound` together with its transitive dependencies in `leanchecker --fresh`, and `make help` lists all available targets. `make audit` updates `audit.expected` only after the build, kernel replay, and axiom validation pass.

The six rules in `leankeel.toml` reject proof holes, custom and nonstandard axioms, unsafe declarations, external declarations, and `implementedBy` overrides.

## License

Apache-2.0
