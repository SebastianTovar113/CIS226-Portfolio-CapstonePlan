# disk-watchdog

A small Bash tool that checks how full the root filesystem (`/`) is and
prints a warning when usage reaches 80%. I built it because I used to find
out a Codespace was low on disk space only after an install or build failed.
(CIS 226 Capstone, Ticket #128.)

## What you need

- Bash and the standard tools `df`, `tail`, `tr`, `date`
- Nothing else. For testing, made-up df-style samples are in `testdata/`.

## How to run

```bash
chmod +x disk-watchdog.sh
./disk-watchdog.sh                          # check the real filesystem
./disk-watchdog.sh --input testdata/df-warn.txt   # check a saved sample
./disk-watchdog.sh --help
```

## Help output

```
Usage: disk-watchdog.sh [--input FILE]

Checks disk usage of / and warns when it reaches 80%.
Every run appends a timestamped line to disk-watchdog.log.

Options:
  --input FILE  Read a saved df-style sample instead of running df
  -h, --help    Show this help and exit

Exit codes:
  0  usage is below the limit
  1  bad or missing input
  2  input is empty, unreadable, or has no percentage
  3  usage reached the limit
```

## Sample output (real runs)

```
$ ./disk-watchdog.sh --input testdata/df-ok.txt
OK: disk usage is 42%
(exit 0)

$ ./disk-watchdog.sh --input testdata/df-warn.txt
WARNING: disk usage is 91% (limit 80%)
(exit 3)

$ ./disk-watchdog.sh --input nope.txt
Error: Input file 'nope.txt' does not exist. Check the path, or run without --input to use df.
(exit 1)

$ ./disk-watchdog.sh --input testdata/df-empty.txt
Error: Input file 'testdata/df-empty.txt' is empty. Save df output into it first: df --output=pcent / > 'testdata/df-empty.txt'
(exit 2)

$ ./disk-watchdog.sh 
OK: disk usage is 17%
(exit 0)
```

The last run uses the real `df` on the machine I tested on, so the number will differ on yours.

## Exit codes

| Code | Meaning |
|------|---------|
| 0 | Usage is below the 80% limit |
| 1 | Bad or missing input (missing file, not a file, over 100%, unknown option) |
| 2 | Input is empty, unreadable, or has no percentage |
| 3 | Usage reached the limit |

## Run log

Every run appends a timestamped line to `disk-watchdog.log` (set `LOG_FILE`
to change the location). The log is in `.gitignore`. Log from the runs above:

```
2026-12-11 21:45:38 [INFO] disk usage 42% is below limit 80%
2026-12-11 21:45:38 [WARN] disk usage 91% reached limit 80%
2026-12-11 21:45:38 [ERROR] Input file 'nope.txt' does not exist. Check the path, or run without --input to use df.
2026-12-11 21:45:38 [ERROR] Input file 'testdata/df-empty.txt' is empty. Save df output into it first: df --output=pcent / > 'testdata/df-empty.txt'
2026-12-11 21:45:38 [INFO] disk usage 17% is below limit 80%
```

## Notes

- All test data is made up. No passwords, keys, IP addresses or workplace data are in this repo.
- The 80% limit is fixed; custom thresholds were cut to keep the tool small.
