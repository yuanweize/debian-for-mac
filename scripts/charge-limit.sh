#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob
paths=(/sys/bus/acpi/drivers/applesmc/*/battery_charge_limit)
if [[ ${#paths[@]} -ne 1 ]]; then
  echo "No unique Apple SMC charge-limit interface found" >&2
  exit 1
fi
path=${paths[0]}
if [[ $# -eq 0 ]]; then
  cat "$path"
  exit 0
fi
if [[ $# -ne 1 || ! $1 =~ ^[0-9]{2,3}$ ]]; then
  echo "Usage: $0 [50-100]" >&2
  exit 2
fi
limit=$((10#$1))
if (( limit < 50 || limit > 100 )); then
  echo "Choose a charge limit from 50 to 100" >&2
  exit 2
fi
if [[ $EUID -ne 0 ]]; then
  echo "Root required to change charge limit" >&2
  exit 1
fi
printf '%s\n' "$limit" > "$path"
actual=$(cat "$path")
[[ "$actual" == "$limit" ]] || { echo "Hardware readback differs: $actual" >&2; exit 1; }
printf 'Apple SMC charge limit: %s%%\n' "$actual"
