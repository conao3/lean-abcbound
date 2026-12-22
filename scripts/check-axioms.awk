# Validate the output of Lean's #print axioms before diffing or updating the snapshot.
/^'Abcbound\.[^']+' does not depend on any axioms$/ {
    count++
    if (seen[$1]++) {
        print "Duplicate axiom report for " $1 > "/dev/stderr"
        failed = 1
    }
    next
}

/^'Abcbound\.[^']+' depends on axioms: \[[^][]+\]$/ {
    count++
    if (seen[$1]++) {
        print "Duplicate axiom report for " $1 > "/dev/stderr"
        failed = 1
    }
    axioms = $0
    sub(/^.*: \[/, "", axioms)
    sub(/\]$/, "", axioms)
    n = split(axioms, names, /, /)
    for (i = 1; i <= n; i++) {
        if (names[i] !~ /^(propext|Classical\.choice|Quot\.sound)$/) {
            print "Unexpected axiom " names[i] " in " $1 > "/dev/stderr"
            failed = 1
        }
    }
    next
}

{
    print "Unexpected audit output: " $0 > "/dev/stderr"
    failed = 1
}

END {
    if (!count) {
        print "No theorem axiom reports found" > "/dev/stderr"
        failed = 1
    }
    if (expected != "" && count != expected + 0) {
        print "Expected " (expected + 0) " theorem axiom reports, got " count > "/dev/stderr"
        failed = 1
    }
    exit (failed + 0)
}
