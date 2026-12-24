#!/bin/bash
# Runs the whole test suite, several files at a time, on a throwaway copy of the project: the real
# project, the real save and an open Godot editor are never touched.
#   tools/run_tests.sh                     every test
#   tools/run_tests.sh test_hints.gd ...   just these files
# GODOT=path/to/Godot and TEST_JOBS=n (default 8, never more than the computer has cores) can be set. Exit code 0 only if every test ran and passed.
set -u
GODOT="${GODOT:-/Users/kodeshpopik/Downloads/Godot.app/Contents/MacOS/Godot}"
JOBS="${TEST_JOBS:-8}"
CORES="$(getconf _NPROCESSORS_ONLN)"; [ "$JOBS" -gt "$CORES" ] && JOBS="$CORES"
JOB_LIMIT_S=180  # a stalled file is stopped after this long, and counts as a failure
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/ctg_tests.XXXXXX")" || exit 2
trap 'rm -rf "$WORK"' EXIT
trap 'exit 130' INT TERM
mkdir "$WORK/project" "$WORK/logs"

# On a Mac an APFS clone: takes about a second and no extra disk space. Elsewhere (GitHub) a plain copy.
COPY=-R; [ "$(uname)" = Darwin ] && COPY=-cR
cd "$ROOT" || exit 2
for entry in .[!.]* *; do
	case "$entry" in .git|build|override.cfg) continue ;; esac
	cp $COPY "$entry" "$WORK/project/" || { echo "Could not copy $entry"; exit 2; }
done
printf '[application]\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name="ctg_art_test"\n' > "$WORK/project/override.cfg"
cd "$WORK/project" || exit 2
"$GODOT" --headless --path . --import > "$WORK/logs/import.txt" 2>&1 || { echo "Import failed:"; tail -20 "$WORK/logs/import.txt"; exit 2; }

if [ $# -gt 0 ]; then files=("$@"); else
	files=(); for f in tests/test_*.gd; do files+=("${f#tests/}"); done
fi
# Long files start first, the longest in shards; the quick ones share a few launches (starting Godot
# takes longer than running them). A file not listed here counts as quick.
shards_for() {
	case "$1" in
		test_trial_stream_games.gd) grep -c '^func test_' "tests/$1" ;;  # one each: several take over 10 s
		test_card_round_games.gd|test_trial_taps.gd) echo 3 ;;
		test_session_lifecycle.gd|test_hints.gd|test_calm_style.gd|test_juice.gd) echo 2 ;;
		test_path_skip.gd|test_bounce.gd|test_buddies.gd) echo 1 ;;
		*) echo 0 ;;
	esac
}
QUICK_GROUPS=4
expected=0; long=""; quick=(); count=0
for f in "${files[@]}"; do
	f="$(basename "$f")"
	[ "$f" = test_runner.gd ] && continue
	[ -f "tests/$f" ] || { echo "No such test file: $f"; exit 2; }
	expected=$((expected + $(grep -c '^func test_' "tests/$f")))
	n=$(shards_for "$f")
	if [ "$n" -eq 0 ]; then
		g=$((count % QUICK_GROUPS)); count=$((count + 1))
		quick[g]="${quick[g]:-}${quick[g]:+,}$f"
	else for ((i = 1; i <= n; i++)); do long+="$f $i/$n"$'\n'; done
	fi
done
jobs_list="$long"
for ((g = 0; g < QUICK_GROUPS && g < count; g++)); do jobs_list+="${quick[g]} 1/1"$'\n'; done

export GODOT WORK JOB_LIMIT_S
run_one() {
	log="$WORK/logs/${1%%,*}.${2%/*}.txt"
	TEST_ONLY="$1" TEST_SHARD="$2" perl -e 'alarm shift; exec @ARGV' "$JOB_LIMIT_S" \
		"$GODOT" --headless --path . --log-file "$log.godot" res://tests/test_runner.tscn > "$log" 2>&1
	code=$?
	grep '^FAIL ' "$log"
	if ! grep -qE '^(ALL PASSED|FAILED )' "$log"; then
		echo "FAIL $1 ($2): stopped before the end (exit $code)" | tee -a "$log"
		tail -5 "$log"
	fi
}
export -f run_one
printf '%s' "$jobs_list" | xargs -P "$JOBS" -L 1 bash -c 'run_one "$1" "$2"' _

passed=$(cat "$WORK"/logs/test_*.txt | grep -c '^PASS ')
failed=$(cat "$WORK"/logs/test_*.txt | grep -c '^FAIL ')
if [ "$failed" -eq 0 ] && [ "$passed" -eq "$expected" ]; then
	echo "ALL PASSED ($passed) in ${SECONDS}s"
else
	echo "FAILED $failed (passed $passed of $expected) in ${SECONDS}s"
	exit 1
fi
