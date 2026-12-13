# shellcheck shell=bash
# pathguard core helpers. Sourced by bin/pathguard and tests/run_tests.sh.

# pg_split STRING
# Print one entry per line, in order, skipping empty fields.
pg_split() {
  local rest=$1
  local item
  while [ -n "$rest" ]; do
    item=${rest%%:*}
    if [ -n "$item" ]; then
      printf '%s\n' "$item"
    fi
    case $rest in
      *:*) rest=${rest#*:} ;;
      *) rest="" ;;
    esac
  done
}

# pg_dedupe
# Read entries on stdin, print the first occurrence of each.
pg_dedupe() {
  local -A seen=()
  local line
  while IFS= read -r line; do
    if [ -z "$line" ]; then
      continue
    fi
    if [ -n "${seen[$line]:-}" ]; then
      continue
    fi
    seen[$line]=1
    printf '%s\n' "$line"
  done
}

# pg_missing
# Read entries on stdin, print the ones that are not directories.
pg_missing() {
  local line
  while IFS= read -r line; do
    if [ -z "$line" ]; then
      continue
    fi
    if [ ! -d "$line" ]; then
      printf '%s\n' "$line"
    fi
  done
}

# pg_join
# Read entries on stdin, print them joined with a colon.
pg_join() {
  local out=""
  local line
  while IFS= read -r line; do
    if [ -z "$line" ]; then
      continue
    fi
    if [ -z "$out" ]; then
      out=$line
    else
      out="$out:$line"
    fi
  done
  printf '%s\n' "$out"
}

# pg_count
# Count non-empty lines on stdin.
pg_count() {
  local n=0
  local line
  while IFS= read -r line; do
    if [ -n "$line" ]; then
      n=$((n + 1))
    fi
  done
  printf '%s\n' "$n"
}

# pg_config_string FILE KEY DEFAULT
# Pull a flat toml value out of the file; quotes and padding are stripped.
pg_config_string() {
  local file=$1
  local key=$2
  local fallback=$3
  local value
  value=$(grep -E "^[[:space:]]*${key}[[:space:]]*=" "$file" 2>/dev/null | head -n 1)
  value=${value#*=}
  value=${value%%#*}
  value=$(printf '%s' "$value" | tr -d '[:space:]"')
  if [ -z "$value" ]; then
    printf '%s\n' "$fallback"
  else
    printf '%s\n' "$value"
  fi
}

# pg_config_bool FILE KEY DEFAULT
# Normalise the usual true/yes/1 spellings to a plain true or false.
pg_config_bool() {
  local raw
  raw=$(pg_config_string "$1" "$2" "$3")
  case $raw in
    true|yes|1) printf 'true\n' ;;
    false|no|0) printf 'false\n' ;;
    *) printf '%s\n' "$3" ;;
  esac
}
