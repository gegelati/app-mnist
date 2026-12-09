#!/usr/bin/env bash

# Average and standard deviation, over the seeds, of all the numeric columns of the last line of the log.csv of each run.
# The runs are the folders <configuration>_S<seed> (see scriptSlurm.sh).
#
# Usage:
#   ./scriptOverview.sh logs                          one table per configuration found in logs (MODE_1_REGS0, MODE_2_REGS30, ...)
#   ./scriptOverview.sh logs/MODE_2_REGS30            one table for the seeds of this configuration
#   ./scriptOverview.sh logs/MODE_2_REGS30_S*/log.csv one table for these files (or run folders)
#
# The runs still in progress count with their current last generation (see the Gen column).

if [[ $# -eq 0 ]]; then
    echo "Usage: $0 <logs folder> | <configuration> | <log.csv files or run folders>"
    echo "  e.g. $0 logs, $0 logs/MODE_2_REGS30, $0 logs/MODE_2_REGS30_S*/log.csv"
    exit 1
fi

shopt -s nullglob

# Print the table of a list of log.csv files: overview <title> <files...>
overview() {
    local title="$1"
    shift
    local tmp
    tmp=$(mktemp)

    local nbRuns=0
    local file header lastLine
    for file in "$@"; do
        [[ -f "$file" ]] || continue

        # Read header and last non-empty line. A run without any generation logged has only the header.
        header=$(head -n 1 "$file")
        lastLine=$(awk 'NF { last=$0 } END { print last }' "$file")
        [[ -n "$header" && -n "$lastLine" && "$lastLine" != "$header" ]] || continue
        nbRuns=$((nbRuns + 1))

        # One "column;value" line per numeric value.
        awk -v header="$header" -v data="$lastLine" '
        BEGIN {
            n = split(header, names, ",")
            split(data, values, ",")
            for (i = 1; i <= n; i++) {
                if (values[i] ~ /^-?[0-9]+([.][0-9]+)?([eE][-+]?[0-9]+)?$/) {
                    print names[i] ";" values[i]
                }
            }
        }' >> "$tmp"
    done

    echo "Configuration: $title ($nbRuns runs with a logged generation, $# log files)"
    awk -F';' '
    {
        name = $1
        value = $2
        sum[name] += value
        sumSq[name] += value * value
        count[name]++
        if (!(name in seen)) {
            seen[name] = 1
            order[++n] = name
        }
    }
    END {
        printf "%-25s %15s %15s\n", "METRIC", "AVG", "STD"
        printf "%-25s %15s %15s\n", "-------------------------", "---------------", "---------------"
        for (i = 1; i <= n; i++) {
            name = order[i]
            avg = sum[name] / count[name]
            variance = sumSq[name] / count[name] - avg * avg
            if (variance < 0) variance = 0
            printf "%-25s %15.6f %15.6f\n", name, avg, sqrt(variance)
        }
    }' "$tmp"
    echo
    rm -f "$tmp"
}

# Several arguments, or a single log.csv file or run folder: one table for them.
if [[ $# -gt 1 || -f "$1" || -f "${1%/}/log.csv" ]]; then
    files=()
    for arg in "$@"; do
        if [[ -f "$arg" ]]; then
            files+=("$arg")
        elif [[ -f "${arg%/}/log.csv" ]]; then
            files+=("${arg%/}/log.csv")
        fi
    done
    if [[ ${#files[@]} -eq 0 ]]; then
        echo "No log.csv file found in the arguments."
        exit 1
    fi
    overview "${#files[@]} given runs" "${files[@]}"
    exit 0
fi

TARGET="${1%/}"

# A folder of runs: one table per configuration, the run folders without their _S<seed>.
if [[ -d "$TARGET" ]]; then
    runFiles=("$TARGET"/*_S*/log.csv)
    if [[ ${#runFiles[@]} -eq 0 ]]; then
        echo "No file matching '$TARGET/*_S*/log.csv' found."
        exit 1
    fi
    configurations=$(for file in "${runFiles[@]}"; do dirname "$file" | sed -E 's/_S[0-9]+$//'; done | sort -u)
    for configuration in $configurations; do
        overview "$configuration" "$configuration"_S*/log.csv
    done
    exit 0
fi

# A configuration: the tables of its seeds.
files=("$TARGET"_S*/log.csv)
if [[ ${#files[@]} -eq 0 ]]; then
    echo "No file matching '${TARGET}_S*/log.csv' found."
    exit 1
fi
overview "$TARGET" "${files[@]}"
