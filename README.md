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

**Problem.** A formal statement of the abc conjecture can miss its intended meaning through one hypothesis, one boundary value, or one exponent, and a Lean proof is only as good as the statement it proves.

**Solution.** abcbound states the conjecture of Masser and Oesterlé over Mathlib alone and proves theorems that pin down what the statement says. One command checks all of it:

```console
$ nix develop --command make check
```

**Before and after.**

| Question about the statement | Reading the definition alone | With abcbound |
|---|---|---|
| Is it the statement in formal-conjectures? | Compare hypotheses by hand | Equivalences with all three formulations, checked against their text in `Test.lean` |
| Is coprimality needed? | Trust the literature | `not_bound_without_coprime` |
| Is the exponent `1 + ε` needed? | Trust the literature | `not_bound_with_exponent_one` |
| Which axioms are used? | Run `#print axioms` yourself | `audit.expected` covers every definition and theorem |

The name joins `abc` with the `bound` in the inequality.

## Status

`Abcbound.ABCConjecture` is a `Prop`, and this library contains no proof of it. The goal is a theorem `Abcbound.abc : Abcbound.ABCConjecture` whose `#print axioms` output lists `propext`, `Classical.choice`, and `Quot.sound` only.

[openai/math](https://github.com/openai/math/tree/d8a83e95f2784780115951f4e26343f0de305676/lean) publishes a Lean development that is reported to prove the conjecture. Andrew Sutherland's [verification page](https://math.mit.edu/~drew/abc/) (updated 2026-12-15, consulted 2026-12-24) reports that the development passes every check, including independent kernels. The page reports that the checked statements have the same text as those in formal-conjectures. abcbound neither imports nor rechecks that proof. [docs/roadmap.md](docs/roadmap.md#external-lean-proof) records how its statements relate to the ones here.

## The statement

`Abcbound/Statement.lean` imports Mathlib alone.

```lean
def rad (n : ℕ) : ℕ := ∏ p ∈ n.primeFactors, p

def ABCConjecture : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ K : ℝ, ∀ a b c : ℕ, 0 < a → 0 < b → a.Coprime b → a + b = c →
    (c : ℝ) < K * (rad (a * b * c) : ℝ) ^ (1 + ε)
```

This is the constant form of the conjecture. [google-deepmind/formal-conjectures](https://github.com/google-deepmind/formal-conjectures/blob/dafc97c41c5b3807281840878d096534769e7876/FormalConjectures/Wikipedia/ABC.lean) states three forms, each assuming `0 < c` and `{a, b, c}` pairwise coprime where `ABCConjecture` assumes `a.Coprime b`. Each form has a counterpart here:

| formal-conjectures | Same hypotheses | Reduced hypotheses | Equivalence |
|---|---|---|---|
| `ABC.abc` | `ABCConjectureFinitePairwise` | `ABCConjectureFinite` | `abcConjectureFinite_iff_pairwise` |
| `ABC.abc.variants.lt_constant_mul` | `ABCConjecturePairwise` | `ABCConjecture` | `abcConjecture_iff_pairwise` |
| `ABC.abc.variants.quality` | `ABCConjectureQualityPairwise` | `ABCConjectureQuality` | `abcConjectureQuality_iff_pairwise` |

`Test.lean` restates the three external statements and checks by `Iff.rfl` that each one is the proposition in the second column.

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

- `Abcbound/Radical.lean`: agreement with Mathlib's `UniqueFactorizationMonoid.radical` on `ℕ` (`rad_eq_radical`), boundary and prime values (`rad_zero`, `rad_one`, `rad_prime`), positivity and thresholds (`rad_pos`, `one_le_rad_cast`, `one_lt_rad_iff`), divisibility and the upper bound (`rad_dvd`, `rad_le`), and products (`rad_mul` and `rad_mul_mul_add` for coprime factors, `rad_mul_dvd` in general).
- `Abcbound/Sanity.lean`: powers of two (`rad_two_pow`) and two theorems showing that weakened statements are false. `not_bound_without_coprime` drops the coprimality hypothesis, with `2 ^ n + 2 ^ n = 2 ^ (n + 1)` as the witness. `not_bound_with_exponent_one` lowers the exponent `1 + ε` to `1`, with `1 + (3 ^ (2 ^ n) - 1) = 3 ^ (2 ^ n)` as the witness.
- `Abcbound/Equivalent.lean`: the predicate `IsAbcTriple` for the hypotheses on a triple, and `ABCConjectureFinite`, the form where, for every `ε > 0`, finitely many triples satisfy `rad (a * b * c) ^ (1 + ε) < c`. `abcConjecture_of_finite`, `finite_of_abcConjecture`, and `abcConjecture_iff_finite` connect it to `ABCConjecture`. `pairwise_coprime_iff`, `isAbcTriple_iff_pairwise`, `abcConjecture_iff_pairwise`, and `abcConjectureFinite_iff_pairwise` connect the reduced and pairwise hypotheses.
- `Abcbound/Quality.lean`: `abcQuality a b c` is `log c / log (rad (a * b * c))`. For positive summands with `a + b = c`, `lt_abcQuality_iff` proves that the quality exceeds `q` exactly when `rad (a * b * c) ^ q < c`. The resulting quality finiteness statement (`ABCConjectureQuality`) is equivalent to the other forms (`abcConjectureFinite_iff_quality`, `abcConjecture_iff_quality`, `abcConjectureQuality_iff_pairwise`); the equivalence does not prove either statement.

Checks on concrete numbers, such as `rad 12 = 6`, are examples in `Test.lean` and are not part of the public API.

`audit.expected` records the axioms that each definition and theorem of the library depends on.

## Where to continue

[docs/roadmap.md](docs/roadmap.md) lists the next steps inside this repository. It also gives the starting point of each stage of the route through inter-universal Teichmüller theory.

## Commands

`make check` checks flake formatting and obtains the prebuilt Mathlib cache. It then runs `make check-local`, which validates source hygiene and version alignment (`make check-source`), builds the library with warnings treated as errors, replays the compiled `Abcbound` module in `leanchecker`, checks the library, audit, and examples with leankeel, validates the axiom audit against the allowed Lean axioms and `audit.expected`, and type-checks the public API examples in `Test.lean` with `lake test`. With Mathlib and Lean already available, run `make check-local` directly to skip the cache download and Nix formatting check. `make check-kernel-fresh` replays `Abcbound` together with its transitive dependencies in `leanchecker --fresh`, `make check-links` checks the external links in the documentation, and `make help` lists all available targets. `make audit` updates `audit.expected` only after the build, kernel replay, and axiom validation pass.

The six rules in `leankeel.toml` reject proof holes, custom and nonstandard axioms, unsafe declarations, external declarations, and `implementedBy` overrides.

`nix build --no-link .#default` packages the Lake source of the library. The flake supports `x86_64-linux`, `aarch64-linux`, and `aarch64-darwin`.

## Trust boundary

`flake.lock` pins the Nix tools: elan, leankeel, and lychee. Two downloads happen outside it. elan fetches the Lean release named in `lean-toolchain`, and `lake exe cache get` fetches prebuilt Mathlib `.olean` files for the revision pinned in `lake-manifest.json`. `make check` therefore trusts the Lean release server, the Mathlib cache, and TLS, and it replays only the `Abcbound` modules in the kernel. `make check-kernel-fresh` also replays the Mathlib declarations they depend on, which leaves the Lean release itself as the trusted part. To avoid the prebuilt files altogether, skip `lake exe cache get` and run `lake build`, which compiles Mathlib from source, before `make check-local`.

## License

Apache-2.0
