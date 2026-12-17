# pathguard-sh

PATH guard for login shells. It splits `$PATH`, drops duplicate entries, and
tells you which directories no longer exist. Pure bash, no dependencies.

## Quick start

git clone https://github.com/tray047/pathguard-sh
cd pathguard-sh
./bin/pathguard audit

Sample output:

    $ ./bin/pathguard audit --path "/usr/bin:/usr/bin:/opt/gone:/bin"
    duplicate  /usr/bin
    missing    /opt/gone
    4 entries, 1 duplicates, 1 missing

## Commands

| command | what it does |
| --- | --- |
| `audit` | list duplicates and missing directories |
| `clean` | print a deduplicated PATH string |
| `snippet` | print the .profile snippet |

## Flags

| flag | default | notes |
| --- | --- | --- |
| `--config PATH` | `config/pathguard.toml` | flat toml with booleans |
| `--path VALUE` | `$PATH` | inspect this string instead |
| `--quiet` | off | drop the summary line |
| `--strict` | off | exit 1 when a directory is missing |
| `-h, --help` | | usage |
| `-v, --version` | | version |

## Config

`config/pathguard.toml` holds three booleans: `dedupe`, `warn_missing` and
`keep_order`. The reader is a grep loop, so keep one key per line and quote
string values.

## Exit codes

| code | meaning |
| --- | --- |
| 0 | clean run |
| 1 | `--strict` found a missing directory |
| 2 | bad usage or unreadable config |

## Tests

    bash tests/run_tests.sh

The harness sources `lib/pathguard.bash` and shells out to `bin/pathguard`
for the exit code checks.
