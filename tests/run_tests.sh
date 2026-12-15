#!/usr/bin/env bash
# Tiny test harness for pathguard. No bats, no network, no fixtures.
set -u

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
# shellcheck source=../lib/pathguard.bash
. "$ROOT/lib/pathguard.bash"

checks=0
failures=0

check_eq() {
  local label=$1
  local expected=$2
  local actual=$3
  checks=$((checks + 1))
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$label"
  else
    failures=$((failures + 1))
    printf 'FAIL %s\n  expected: %s\n  actual:   %s\n' "$label" "$expected" "$actual"
  fi
}

check_exit() {
  local label=$1
  local expected=$2
  shift 2
  local code
  checks=$((checks + 1))
  "$@" >/dev/null 2>&1
  code=$?
  if [ "$code" -eq "$expected" ]; then
    printf 'ok   %s\n' "$label"
  else
    failures=$((failures + 1))
    printf 'FAIL %s\n  expected exit %s, got %s\n' "$label" "$expected" "$code"
  fi
}

split_out=$(pg_split "/usr/bin:/bin:/usr/bin")
check_eq "split keeps every entry" "3" "$(printf '%s\n' "$split_out" | pg_count)"

check_eq "split skips empty fields" "/a:/b" "$(pg_split "/a::/b" | pg_join)"

check_eq "dedupe keeps first order" "/a:/b:/c" \
  "$(printf '%s\n' "/a" "/b" "/a" "/c" "/b" | pg_dedupe | pg_join)"

check_eq "join drops blanks" "/a:/b" "$(printf '%s\n' "/a" "" "/b" | pg_join)"

check_eq "missing reports absent dirs" "/nope/not/here" \
  "$(printf '%s\n' "/nope/not/here" "/tmp" | pg_missing)"

check_eq "config reads a boolean" "true" \
  "$(pg_config_bool "$ROOT/config/pathguard.toml" dedupe false)"

check_eq "config falls back" "false" \
  "$(pg_config_bool "$ROOT/config/pathguard.toml" no_such_key false)"

check_eq "clean dedupes" "/tmp:/bin" \
  "$(bash "$ROOT/bin/pathguard" clean --path "/tmp:/bin:/tmp")"

check_exit "audit exits 0 on a clean path" 0 \
  bash "$ROOT/bin/pathguard" audit --quiet --path "/tmp:/tmp"

check_exit "strict exits 1 on a missing dir" 1 \
  bash "$ROOT/bin/pathguard" audit --quiet --strict --path "/nope/not/here"

check_exit "unknown flag exits 2" 2 \
  bash "$ROOT/bin/pathguard" audit --bogus

check_exit "missing config exits 2" 2 \
  bash "$ROOT/bin/pathguard" audit --config "$ROOT/config/absent.toml"

printf '\n%s checks, %s failures\n' "$checks" "$failures"
[ "$failures" -eq 0 ] || exit 1
