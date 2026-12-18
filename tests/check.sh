#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

fail() { printf 'not ok - %s\n' "$1" >&2; exit 1; }
pass() { printf 'ok - %s\n' "$1"; }

for file in .vimrc install.sh lib/backup.sh config/vim-basics.yml tests/check.sh README.md LICENSE; do
  [[ -f "${ROOT_DIR}/${file}" ]] || fail "missing ${file}"
done
pass "required files"

grep -qx 'set number' "${ROOT_DIR}/.vimrc" || fail "line numbers"
grep -qx 'set expandtab' "${ROOT_DIR}/.vimrc" || fail "expandtab"
grep -qx 'set shiftwidth=4' "${ROOT_DIR}/.vimrc" || fail "shiftwidth"
pass "vimrc settings"

python3 - "${ROOT_DIR}/config/vim-basics.yml" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)

required = {"target", "source", "backup_existing", "state_dirs"}
missing = required.difference(data)
if missing:
    raise SystemExit("missing config keys: " + ", ".join(sorted(missing)))
if not isinstance(data["state_dirs"], list) or not data["state_dirs"]:
    raise SystemExit("state_dirs must be a non-empty list")
PY
pass "config parses"

bash -n "${ROOT_DIR}/install.sh"
bash -n "${ROOT_DIR}/lib/backup.sh"
bash -n "${ROOT_DIR}/tests/check.sh"
pass "shell syntax"

tmp_home="$(mktemp -d)"
trap 'rm -rf "${tmp_home}"' EXIT
export HOME="${tmp_home}"
# shellcheck source=../lib/backup.sh
source "${ROOT_DIR}/lib/backup.sh"
touch "${tmp_home}/sample"
backup_file "${tmp_home}/sample" 1 > "${tmp_home}/backup.out"
grep -q 'would backup' "${tmp_home}/backup.out" || fail "backup dry run output"
pass "backup dry run"

printf 'all checks passed\n'
