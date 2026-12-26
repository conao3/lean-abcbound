# CI execution time

Verified wins: 0. Credited savings: 0 execution seconds per run. Queue time excluded.

The check job caches elan and Mathlib by OS, toolchain and manifest. It runs one make check, including cache retrieval and one check-local. The links job runs independently. Both jobs enter the default Nix shell, which includes leankeel built from locked Rust source. No explicit shared Nix store cache appears in ci.yml. The links target uses lychee and make, so a smaller shell could avoid that build on a cold runner. Nix is unavailable in this VM and the cost of this step is unmeasured.

PR concurrency cancels superseded runs. Job limits are 45 and 15 minutes. No max-jobs restriction or direct Cargo build appears. The single leanchecker thread limits memory during replay. The Makefile documents over 14 GB with four threads versus 0.3 GB with one.

All three action references use release tags matching actions.lock. No workflow changes require a lock update.
