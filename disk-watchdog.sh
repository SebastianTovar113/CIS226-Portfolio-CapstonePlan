#!/bin/bash
# disk-watchdog.sh - Warn when the root filesystem is nearly full.
# Exit codes: 0 below limit, 1 bad or missing input, 2 empty or unreadable
# input, 3 limit reached.
set -euo pipefail

readonly LIMIT=80                                  # warn at or above this percent used
readonly LOG_FILE="${LOG_FILE:-disk-watchdog.log}" # run log, appended on every run

# Print how to use the tool.
usage() {
    cat <<USAGE
Usage: disk-watchdog.sh [--input FILE]

Checks disk usage of / and warns when it reaches ${LIMIT}%.
Every run appends a timestamped line to ${LOG_FILE}.

Options:
  --input FILE  Read a saved df-style sample instead of running df
  -h, --help    Show this help and exit

Exit codes:
  0  usage is below the limit
  1  bad or missing input
  2  input is empty, unreadable, or has no percentage
  3  usage reached the limit
USAGE
}

# Append a timestamped line to the log. Args: LEVEL MESSAGE
log() {
    printf '%s [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1" "$2" >> "$LOG_FILE"
}

# Print an error, log it, and exit with the given code. Args: MESSAGE CODE
die() {
    echo "Error: $1" >&2
    log ERROR "$1"
    exit "$2"
}

# Stop early if the --input file cannot be used. Args: FILE
check_input_file() {
    local file=$1
    [[ -e $file ]] || die "Input file '$file' does not exist. Check the path, or run without --input to use df." 1
    [[ -f $file ]] || die "'$file' is not a regular file. Give the path to a saved df sample." 1
    [[ -r $file ]] || die "Input file '$file' is not readable. Check its permissions with: ls -l '$file'" 2
    [[ -s $file ]] || die "Input file '$file' is empty. Save df output into it first: df --output=pcent / > '$file'" 2
}

# Print the percent used as a plain number. Args: [INPUT_FILE]
read_usage() {
    if [[ -n ${1:-} ]]; then
        tail -n 1 "$1" | tr -dc '0-9'
    else
        df --output=pcent / | tail -n 1 | tr -dc '0-9'
    fi
}

# Exit 2 if no number was found, exit 1 if it is not between 0 and 100. Args: VALUE
validate_usage() {
    [[ -n $1 ]] || die "No percentage found in the input. The last line should look like '42%'." 2
    (( 10#$1 <= 100 )) || die "Usage '$1%' is not between 0 and 100. Check the input file." 1
}

main() {
    local input="" usage_pct
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help) usage; exit 0 ;;
            --input)
                [[ $# -ge 2 ]] || die "--input needs a file name, for example: --input testdata/df-ok.txt" 1
                input=$2; shift 2 ;;
            *) die "Unknown option '$1'. Run 'disk-watchdog.sh --help' to see valid options." 1 ;;
        esac
    done

    [[ -z $input ]] || check_input_file "$input"
    usage_pct=$(read_usage "$input")
    validate_usage "$usage_pct"

    if (( 10#$usage_pct >= LIMIT )); then
        echo "WARNING: disk usage is ${usage_pct}% (limit ${LIMIT}%)"
        log WARN "disk usage ${usage_pct}% reached limit ${LIMIT}%"
        exit 3
    fi
    echo "OK: disk usage is ${usage_pct}%"
    log INFO "disk usage ${usage_pct}% is below limit ${LIMIT}%"
}

main "$@"
