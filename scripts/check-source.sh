#!/usr/bin/env sh
set -eu

mode=source
audit_output=audit.expected
run_tests=1

while [ "$#" -gt 0 ]; do
    case "$1" in
        --verify-output)
            if [ "$#" -lt 2 ]; then
                printf 'Missing argument for --verify-output\n' >&2
                exit 2
            fi
            mode=verify
            audit_output=$2
            shift 2
            ;;
        --count-declarations)
            mode=count
            shift
            ;;
        --no-self-test)
            run_tests=0
            shift
            ;;
        *)
            printf 'Unknown option: %s\n' "$1" >&2
            exit 2
            ;;
    esac
done

strip_lean_comments_and_strings() {
    awk '
    BEGIN { depth = 0; in_str = 0 }
    {
        line = $0
        out = ""
        i = 1
        len = length(line)
        while (i <= len) {
            c = substr(line, i, 1)
            two = substr(line, i, 2)
            if (depth > 0) {
                if (two == "/-") {
                    depth++
                    i += 2
                } else if (two == "-/") {
                    depth--
                    i += 2
                } else {
                    i++
                }
            } else if (in_str) {
                # Keep interpolated strings visible because they can contain terms.
                if (interpolated) {
                    out = out c
                }
                if (c == "\\" && i < len) {
                    i++
                    if (interpolated) {
                        out = out substr(line, i, 1)
                    }
                } else if (c == "\"") {
                    in_str = 0
                }
                i++
            } else {
                if (two == "--") {
                    break
                } else if (two == "/-") {
                    depth = 1
                    i += 2
                } else if (substr(line, i, 3) == "\047\"\047") {
                    # A double quote in a character literal does not open a string.
                    out = out " "
                    i += 3
                } else if (c == "\"") {
                    in_str = 1
                    interpolated = (i > 1 && substr(line, i - 1, 1) == "!")
                    out = out (interpolated ? c : " ")
                    i++
                } else {
                    out = out c
                    i++
                }
            }
        }
        print out
    }
    END {
        if (depth > 0) {
            print "Unclosed block comment" > "/dev/stderr"
            exit 1
        }
    }
    ' "$@"
}

extract_declarations() {
    strip_lean_comments_and_strings "$@" | awk '
    {
        line = $0
        sub(/^[[:space:]]+/, "", line)
        if (line == "") next
        while (line ~ /^@\[[^]]*\][[:space:]]*/) {
            sub(/^@\[[^]]*\][[:space:]]*/, "", line)
        }
        while (line ~ /^(public|private|protected|noncomputable|scoped|nonrec)[[:space:]]+/) {
            sub(/^(public|private|protected|noncomputable|scoped|nonrec)[[:space:]]+/, "", line)
        }
        if (pending || sub(/^(theorem|lemma|def|abbrev)([[:space:]]+|$)/, "", line)) {
            pending = (line == "")
            if (pending) next
            sub(/[[:space:]:({\[⦃].*/, "", line)
            if (line != "") {
                print line
            }
        }
    }
    '
}

check_versions() {
    tc_raw=$(tr -d '[:space:]' < lean-toolchain)
    tc_ver=${tc_raw#*:}
    if [ -z "$tc_ver" ] || [ "$tc_ver" = "$tc_raw" ]; then
        printf 'Invalid lean-toolchain format: %s\n' "$tc_raw" >&2
        exit 1
    fi

    lake_ver=$(awk '
        $0 == "[[require]]" { in_req = 1; is_mathlib = 0; next }
        /^\[/ { in_req = 0 }
        in_req && /^[[:space:]]*name[[:space:]]*=[[:space:]]*"mathlib"[[:space:]]*$/ { is_mathlib = 1; next }
        in_req && is_mathlib && /^[[:space:]]*rev[[:space:]]*=/ {
            line = $0
            sub(/^[^"]*"/, "", line)
            sub(/".*$/, "", line)
            print line
            exit
        }
    ' lakefile.toml)

    if [ "$lake_ver" != "$tc_ver" ]; then
        printf 'Version mismatch: lean-toolchain has %s, lakefile.toml mathlib rev has %s\n' "$tc_ver" "${lake_ver:-<missing>}" >&2
        exit 1
    fi

    if ! grep -Fq "Lean-${tc_ver}-" README.md || ! grep -Fq "alt=\"Lean ${tc_ver}\"" README.md; then
        printf 'Version mismatch: README.md badge does not match lean-toolchain (%s)\n' "$tc_ver" >&2
        exit 1
    fi
}

check_forbidden() {
    tmp_stripped=$(mktemp "${TMPDIR:-/tmp}/abcbound-stripped.XXXXXX")
    trap 'rm -f "$tmp_stripped"' EXIT

    failed=0
    for f in "$@"; do
        strip_lean_comments_and_strings "$f" > "$tmp_stripped"
        matches=$(grep -nE '(^|[^[:alnum:]_'\''])(sorry|admit|native_decide|run_cmd|elab|ofReduceBool|ofReduceNat|trustCompiler)([^[:alnum:]_'\'']|$)|(^|[^[:alnum:]_'\''])#eval([^[:alnum:]_'\'']|$)|(^|[[:space:]])axiom([[:space:]]|$)' "$tmp_stripped" || true)
        if [ -n "$matches" ]; then
            printf '%s\n' "$matches" | sed "s|^|$f:|" >&2
            failed=1
        fi
    done
    rm -f "$tmp_stripped"
    trap - EXIT

    if [ "$failed" -ne 0 ]; then
        printf 'Forbidden proof or declaration syntax\n' >&2
        exit 1
    fi
}

check_audited_against_output() {
    out_file=$1
    shift
    if [ ! -f "$out_file" ]; then
        printf 'Audit output file not found: %s\n' "$out_file" >&2
        exit 1
    fi

    declarations=$(extract_declarations "$@")
    missing=$(printf '%s\n' "$declarations" | awk -v out="$out_file" '
        BEGIN {
            while ((getline line < out) > 0) {
                if (line ~ /^'\''Abcbound\.[^'\'']+'\'' (does not depend on any axioms|depends on axioms: )/) {
                    name = line
                    sub(/^'\''Abcbound\./, "", name)
                    sub(/'\''.*$/, "", name)
                    audited[name] = 1
                }
            }
            close(out)
        }
        NF > 0 {
            if (!($0 in audited)) {
                print $0
            }
        }
    ')

    if [ -n "$missing" ]; then
        printf 'Unaudited declarations (missing from %s):\n%s\n' "$out_file" "$missing" >&2
        exit 1
    fi
}

lib_files=$(
    printf 'Abcbound.lean\n'
    if [ -d Abcbound ]; then
        find Abcbound -type f -name '*.lean' | LC_ALL=C sort
    fi
)

all_files=$(
    printf '%s\n' "$lib_files"
    printf 'Audit.lean\nTest.lean\n'
)

if [ "$mode" = count ]; then
    # shellcheck disable=SC2086
    extract_declarations $lib_files | awk 'NF > 0 { c++ } END { print c + 0 }'
    exit 0
fi

if [ "$mode" = verify ]; then
    # shellcheck disable=SC2086
    check_audited_against_output "$audit_output" $lib_files
    # shellcheck disable=SC2086
    expected_count=$(extract_declarations $lib_files | awk 'NF > 0 { c++ } END { print c + 0 }')
    awk -v expected="$expected_count" -f scripts/check-axioms.awk "$audit_output"
    exit 0
fi

check_versions
# shellcheck disable=SC2086
check_forbidden $all_files

# Also verify Audit.lean mentions every library theorem and definition outside comments before building.
stripped_audit=$(mktemp "${TMPDIR:-/tmp}/abcbound-audit-src.XXXXXX")
trap 'rm -f "$stripped_audit"' EXIT
strip_lean_comments_and_strings Audit.lean > "$stripped_audit"
# shellcheck disable=SC2086
missing_in_src=$(extract_declarations $lib_files | awk -v src="$stripped_audit" '
    BEGIN {
        while ((getline line < src) > 0) {
            if (line ~ /^[[:space:]]*#print[[:space:]]+axioms[[:space:]]+Abcbound\./) {
                sub(/^[[:space:]]*#print[[:space:]]+axioms[[:space:]]+Abcbound\./, "", line)
                sub(/[[:space:]].*$/, "", line)
                listed[line] = 1
            }
        }
        close(src)
    }
    NF > 0 {
        if (!($0 in listed)) {
            print $0
        }
    }
')
rm -f "$stripped_audit"
trap - EXIT

if [ -n "$missing_in_src" ]; then
    printf 'Unaudited declarations (missing #print axioms in Audit.lean):\n%s\n' "$missing_in_src" >&2
    exit 1
fi

if [ "$run_tests" -eq 1 ]; then
    sh scripts/test-audit-guards.sh
fi
