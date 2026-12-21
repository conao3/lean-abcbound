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

This is the constant form of the conjecture. It has the same shape as `abc.variants.lt_constant_mul` in [google-deepmind/formal-conjectures](https://github.com/google-deepmind/formal-conjectures/blob/main/FormalConjectures/Wikipedia/ABC.lean).

## Checked results

- `Abcbound/Sanity.lean`: values of `rad` on concrete inputs, and `not_bound_without_coprime`. That theorem shows the bound fails once you drop the coprimality hypothesis, with `2 ^ n + 2 ^ n = 2 ^ (n + 1)` as the witness.
- `Abcbound/Radical.lean`: agreement with Mathlib's `UniqueFactorizationMonoid.radical` on `ℕ` (`rad_eq_radical`), positivity and the threshold at one (`rad_pos`, `one_lt_rad_iff`), divisibility and the upper bound (`rad_dvd`, `rad_le`), and multiplication for coprime factors (`rad_mul`, `rad_mul_mul_add`).
- `Abcbound/Equivalent.lean`: `abcConjecture_iff_pairwise` and `abcConjecture_iff_finite`. The first covers the statement with `c` positive and `{a, b, c}` pairwise coprime. The second covers the form where, for every `ε > 0`, finitely many coprime triples satisfy `rad (a * b * c) ^ (1 + ε) < c`.
- `Abcbound/Quality.lean`: `abcQuality a b c` is `log c / log (rad (a * b * c))`. For positive summands with `a + b = c`, `lt_abcQuality_iff` proves that the quality exceeds `q` exactly when `rad (a * b * c) ^ q < c`. The resulting quality finiteness statement is equivalent to the other forms (`abcConjectureFinite_iff_quality`, `abcConjecture_iff_quality`); the equivalence does not prove either statement.

`audit.expected` records the axioms each of these theorems depends on.

## Where to continue

[docs/roadmap.md](docs/roadmap.md) lists the next steps inside this repository. It also gives the starting point of each stage of the route through inter-universal Teichmüller theory.

## Commands

```console
$ nix develop --command make check
```

`make check` checks flake formatting and obtains the prebuilt Mathlib cache. It then runs `make check-local`, which builds the library with warnings treated as errors, checks the library, audit and examples with leankeel, validates the axiom audit against the allowed Lean axioms and `audit.expected`, and type-checks the public API examples in `Test.lean`. With Mathlib and Lean already available, run `make check-local` directly to skip the cache download and Nix formatting check. `make audit` updates `audit.expected` only after the build and axiom validation pass.

The six rules in `leankeel.toml` reject proof holes, custom and nonstandard axioms, unsafe declarations, external declarations and `implementedBy` overrides.

## License

Apache-2.0
