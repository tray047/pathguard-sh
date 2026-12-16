#!/usr/bin/env bash
# Drop this in ~/.profile (or ~/.bash_profile) to guard PATH at login.
# Expects pathguard on PATH, e.g. a checkout in ~/src/pathguard.

if command -v pathguard >/dev/null 2>&1; then
  _pg_clean=$(pathguard clean 2>/dev/null)
  if [ -n "$_pg_clean" ]; then
    PATH=$_pg_clean
    export PATH
  fi
  unset _pg_clean
fi
