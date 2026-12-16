# shellcheck shell=bash

backup_file() {
  local source_path="${1:?source path required}"
  local dry_run="${2:-0}"
  local stamp
  stamp="$(date +%Y%m%d%H%M%S)"
  local backup_dir="${HOME}/.vim/backup"
  local target="${backup_dir}/$(basename "$source_path").${stamp}"
  if [[ "$dry_run" -eq 1 ]]; then
    printf 'would backup %s to %s\n' "$source_path" "$target"
    return 0
  fi
  mkdir -p "$backup_dir"
  cp -p "$source_path" "$target"
  printf 'backed up %s to %s\n' "$source_path" "$target"
}
