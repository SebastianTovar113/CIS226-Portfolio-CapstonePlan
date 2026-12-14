# Written walkthrough (equivalent to the 60-90 second screencast)

1. **Help:** `./disk-watchdog.sh --help` prints usage and the exit codes; `echo $?` shows 0.
2. **Normal run:** `./disk-watchdog.sh --input testdata/df-ok.txt` prints
   `OK: disk usage is 42%` and exits 0.
3. **Warning:** `./disk-watchdog.sh --input testdata/df-warn.txt` prints
   `WARNING: disk usage is 91% (limit 80%)` and exits 3.
4. **Error cases:** `--input nope.txt` exits 1 with a message that says to check the path;
   `--input testdata/df-empty.txt` exits 2 and says how to fill the file.
5. **Real check:** `./disk-watchdog.sh` with no options reads the real `df`.
6. **Log and history:** `cat disk-watchdog.log` shows a timestamped line per run;
   `git log --oneline` shows the commits.
