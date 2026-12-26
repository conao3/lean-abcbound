#!/usr/bin/env sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
workdir=$(mktemp -d "${TMPDIR:-/tmp}/abcbound-guard-test.XXXXXX")
trap 'rm -rf "$workdir"' EXIT

setup_fixture() {
    dir=$1
    rm -rf "$dir"
    mkdir -p "$dir/Abcbound/Nested" "$dir/scripts"
    cp "$repo_root/lean-toolchain" "$repo_root/lakefile.toml" "$repo_root/README.md" "$dir/"
    cp "$repo_root/scripts/check-source.sh" "$repo_root/scripts/check-axioms.awk" "$dir/scripts/"

    cat > "$dir/Abcbound.lean" <<'EOF'
import Abcbound.Basic
EOF
    cat > "$dir/Abcbound/Basic.lean" <<'EOF'
namespace Abcbound
/-- Keep comments talking about sorry, axiom, #eval, and native_decide harmless. -/
-- Another comment mentioning sorry and run_cmd.
theorem base_ok : True := trivial
/-- A definition is audited in the same way as a theorem. -/
def base_def : Nat := 0
end Abcbound
EOF
    cat > "$dir/Abcbound/Nested/Sub.lean" <<'EOF'
namespace Abcbound
theorem sub_ok [Inhabited Nat] ⦃n : Nat⦄ : n = n := rfl
end Abcbound
EOF
    cat > "$dir/Audit.lean" <<'EOF'
import Abcbound
#print axioms Abcbound.base_ok
#print axioms Abcbound.base_def
#print axioms Abcbound.sub_ok
EOF
    cat > "$dir/Test.lean" <<'EOF'
import Abcbound
example : True := Abcbound.base_ok
EOF
    cat > "$dir/audit.out" <<'EOF'
'Abcbound.base_ok' does not depend on any axioms
'Abcbound.base_def' does not depend on any axioms
'Abcbound.sub_ok' depends on axioms: [propext, Classical.choice, Quot.sound]
EOF
}

expect_fail() {
    desc=$1
    shift
    if "$@" >/dev/null 2>&1; then
        printf 'Guard test failed (expected non-zero exit): %s\n' "$desc" >&2
        exit 1
    fi
}

expect_pass() {
    desc=$1
    shift
    if ! "$@" >/dev/null 2>&1; then
        printf 'Guard test failed (expected zero exit): %s\n' "$desc" >&2
        exit 1
    fi
}

# 0. Baseline valid fixture passes both source and output checks (including comments with forbidden words).
setup_fixture "$workdir/case0"
expect_pass "valid baseline source" sh -c "cd '$workdir/case0' && sh scripts/check-source.sh --no-self-test"
expect_pass "valid baseline output" sh -c "cd '$workdir/case0' && sh scripts/check-source.sh --verify-output audit.out"

# 1. sorry injection in nested file or Test.lean fails.
setup_fixture "$workdir/case1"
printf 'theorem bad : True := by sorry\n' >> "$workdir/case1/Abcbound/Nested/Sub.lean"
printf '#print axioms Abcbound.bad\n' >> "$workdir/case1/Audit.lean"
expect_fail "sorry in nested module" sh -c "cd '$workdir/case1' && sh scripts/check-source.sh --no-self-test"

setup_fixture "$workdir/case1b"
printf '#eval 1 + 1\n' >> "$workdir/case1b/Test.lean"
expect_fail "#eval in Test.lean" sh -c "cd '$workdir/case1b' && sh scripts/check-source.sh --no-self-test"

# Ordinary strings are harmless, but a proof after the closing quote is still checked.
setup_fixture "$workdir/strings"
(
    cd "$workdir/strings"
    printf '%s\n' 'example : String := "sorry"' >> Test.lean
    printf '%s\n' 'example : String := "escaped \" sorry -- /-"' >> Test.lean
    expect_pass "quoted sorry" sh scripts/check-source.sh --no-self-test
    printf '%s\n' 'example : "sorry" = "sorry" := by sorry' >> Test.lean
    expect_fail "sorry after string" sh scripts/check-source.sh --no-self-test
)

# 2. Modified/attributed unaudited theorem fails.
setup_fixture "$workdir/case2"
printf '@[simp] protected noncomputable theorem hidden_thm : True := trivial\n' >> "$workdir/case2/Abcbound/Basic.lean"
expect_fail "attributed modified unaudited theorem" sh -c "cd '$workdir/case2' && sh scripts/check-source.sh --no-self-test"

for decl in 'def hidden_def : Nat := 0' '@[expose] public noncomputable def hidden_def : Nat := 0' 'abbrev hidden_def : Nat := 0' 'public theorem hidden_thm : True := trivial'; do
    setup_fixture "$workdir/case2b"
    printf '%s\n' "$decl" >> "$workdir/case2b/Abcbound/Basic.lean"
    expect_fail "unaudited declaration: $decl" sh -c "cd '$workdir/case2b' && sh scripts/check-source.sh --no-self-test"
done
setup_fixture "$workdir/case2c"
sed '/base_def/d' "$workdir/case2c/audit.out" > "$workdir/case2c/audit.missing"
expect_fail "missing definition in actual audit output" sh -c "cd '$workdir/case2c' && sh scripts/check-source.sh --verify-output audit.missing"

# A declaration name can follow the keyword on a later line.
setup_fixture "$workdir/split"
(
    cd "$workdir/split"
    cat >> Abcbound/Basic.lean <<'EOF'
namespace Abcbound
theorem
  -- The name follows a comment.
  extra : True := trivial
end Abcbound
EOF
    expect_fail "unlisted split theorem" sh scripts/check-source.sh --no-self-test
    expect_fail "unreported split theorem" sh scripts/check-source.sh --verify-output audit.out
    printf '#print axioms Abcbound.extra\n' >> Audit.lean
    printf "'Abcbound.extra' does not depend on any axioms\n" >> audit.out
    expect_pass "listed split theorem" sh scripts/check-source.sh --no-self-test
    expect_pass "reported split theorem" sh scripts/check-source.sh --verify-output audit.out
)

# 3. Block-commented #print axioms spoofing in Audit.lean fails both source and output verification.
setup_fixture "$workdir/case3"
cat > "$workdir/case3/Audit.lean" <<'EOF'
import Abcbound
#print axioms Abcbound.base_ok
#print axioms Abcbound.base_def
/-
#print axioms Abcbound.sub_ok
-/
EOF
expect_fail "block-commented #print axioms in Audit.lean" sh -c "cd '$workdir/case3' && sh scripts/check-source.sh --no-self-test"
sed '/sub_ok/d' "$workdir/case3/audit.out" > "$workdir/case3/audit.missing"
expect_fail "missing theorem in actual audit output" sh -c "cd '$workdir/case3' && sh scripts/check-source.sh --verify-output audit.missing"

# 4. Non-standard axiom fails.
setup_fixture "$workdir/case4"
cat > "$workdir/case4/audit.bad_ax" <<'EOF'
'Abcbound.base_ok' depends on axioms: [sorryAx]
'Abcbound.base_def' does not depend on any axioms
'Abcbound.sub_ok' depends on axioms: [propext]
EOF
expect_fail "non-standard axiom sorryAx" sh -c "cd '$workdir/case4' && sh scripts/check-source.sh --verify-output audit.bad_ax"

# 5. Duplicate report fails.
setup_fixture "$workdir/case5"
cat > "$workdir/case5/audit.dup" <<'EOF'
'Abcbound.base_ok' does not depend on any axioms
'Abcbound.base_ok' does not depend on any axioms
EOF
expect_fail "duplicate theorem report in check-axioms.awk" awk -v expected=2 -f "$repo_root/scripts/check-axioms.awk" "$workdir/case5/audit.dup"

# 6. Count mismatch fails.
setup_fixture "$workdir/case6"
expect_fail "count mismatch in check-axioms.awk" awk -v expected=4 -f "$repo_root/scripts/check-axioms.awk" "$workdir/case6/audit.out"

# 7. Version mismatch fails.
setup_fixture "$workdir/case7"
printf 'leanprover/lean4:v4.99.0\n' > "$workdir/case7/lean-toolchain"
expect_fail "lean-toolchain version mismatch" sh -c "cd '$workdir/case7' && sh scripts/check-source.sh --no-self-test"
