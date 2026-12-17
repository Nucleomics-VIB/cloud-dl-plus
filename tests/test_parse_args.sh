#!/usr/bin/env bash
# test_parse_args.sh - checks of the argument loop in cloud-dl (issue #3)
# Stephane Plaisance - VIB Nucleomics Core - 2026-12-17 - for cloud-dl 1.7.4
#
# Run from any folder: bash tests/test_parse_args.sh
# Needs bash, awk and shellcheck. It does not read ~/.cloudconf and does not
# connect to a server: it loads only the parse_args function, with stubs.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
script="$here/../cloud-dl"
fail=0

# 1. The script parses.
if bash -n "$script"; then
	echo "ok   bash -n cloud-dl"
else
	echo "FAIL bash -n cloud-dl"; fail=1
fi

# 2. shellcheck finds no text comparison of numbers (SC2071).
if ! command -v shellcheck >/dev/null; then
	echo "FAIL shellcheck is not installed"; fail=1
elif out=$(shellcheck --include=SC2071 "$script"); then
	echo "ok   shellcheck --include=SC2071 cloud-dl"
else
	echo "FAIL shellcheck --include=SC2071 cloud-dl"; echo "$out"; fail=1
fi

# 3. parse_args reads all of 12 arguments (6 pairs of -k <dir>).
#    _mkdir is a stub that prints its argument.
fn=$(awk '/^parse_args\(\)\{/{p=1} p{print} p&&/^\}/{exit}' "$script")
got=$(
	# shellcheck disable=SC2329  # the eval'd parse_args calls these stubs
	_mkdir(){ echo "mkdir $1"; }
	# shellcheck disable=SC2329
	usage(){ echo "usage"; }
	eval "$fn"
	parse_args -k d1 -k d2 -k d3 -k d4 -k d5 -k d6
)
want=$(printf 'mkdir d%s\n' 1 2 3 4 5 6)
if [ "$got" == "$want" ]; then
	echo "ok   parse_args reads 12 arguments"
else
	echo "FAIL parse_args reads 12 arguments"
	echo "  want: $(echo "$want" | tr '\n' ' ')"
	echo "  got:  $(echo "$got" | tr '\n' ' ')"
	fail=1
fi

exit "$fail"
