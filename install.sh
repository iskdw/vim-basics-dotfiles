#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${ROOT_DIR}/config/vim-basics.yml"
# shellcheck source=lib/backup.sh
source "${ROOT_DIR}/lib/backup.sh"

DRY_RUN=0
FORCE=0

usage() {
  printf 'usage: %s [--dry-run] [--force]\n' "${0##*/}"
}

while (($#)); do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --force) FORCE=1 ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'unknown option: %s\n' "$1" >&2; exit 2 ;;
  esac
  shift
done

CONFIG_OUTPUT="$(python3 - "$CONFIG_FILE" <<'PY'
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

print(data["target"])
print(data["source"])
print("true" if data["backup_existing"] else "false")
for path in data["state_dirs"]:
    print(path)
PY
)"
mapfile -t CONFIG_VALUES <<< "$CONFIG_OUTPUT"

TARGET_NAME="${CONFIG_VALUES[0]}"
SOURCE_NAME="${CONFIG_VALUES[1]}"
BACKUP_EXISTING="${CONFIG_VALUES[2]}"
STATE_DIRS=("${CONFIG_VALUES[@]:3}")

TARGET="${HOME}/${TARGET_NAME}"
SOURCE="${ROOT_DIR}/${SOURCE_NAME}"

[[ -f "$SOURCE" ]] || { printf 'missing source: %s\n' "$SOURCE" >&2; exit 1; }

for rel in "${STATE_DIRS[@]}"; do
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf 'would create state directory %s\n' "${HOME}/${rel}"
  else
    mkdir -p "${HOME}/${rel}"
  fi
done

if [[ -e "$TARGET" && ! -L "$TARGET" ]]; then
  if [[ "$BACKUP_EXISTING" == "true" || "$FORCE" -eq 1 ]]; then
    backup_file "$TARGET" "$DRY_RUN"
  else
    printf 'target exists: %s\n' "$TARGET" >&2
    exit 1
  fi
elif [[ -L "$TARGET" && "$FORCE" -eq 1 ]]; then
  backup_file "$TARGET" "$DRY_RUN"
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
  printf 'would link %s -> %s\n' "$SOURCE" "$TARGET"
  exit 0
fi

ln -sfn "$SOURCE" "$TARGET"
printf 'linked %s -> %s\n' "$TARGET" "$SOURCE"
