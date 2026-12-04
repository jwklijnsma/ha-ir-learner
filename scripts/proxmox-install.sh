#!/usr/bin/env bash
# Run on a Proxmox VE host: finds the Home Assistant LXC and runs install.sh in it.
#
#   bash proxmox-install.sh          # find the container by its name
#   bash proxmox-install.sh 119      # or give the container ID
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
RAW="${HA_IR_LEARNER_RAW:-https://raw.githubusercontent.com/jwklijnsma/ha-ir-learner/main}"

command -v pct >/dev/null || { echo "!! pct not found - run this on the Proxmox host" >&2; exit 1; }
CTID=${1:-$(pct list | awk 'NR>1 && tolower($0) ~ /home-?assistant|hass/ {print $1; exit}')}
[ -n "$CTID" ] || { echo "!! no Home Assistant LXC found; run: $0 <ctid>" >&2; pct list; exit 1; }
echo ">> Home Assistant LXC: $CTID ($(pct config "$CTID" | awk '/^hostname/{print $2}'))"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/scripts" "$TMP/packages"
if [ -f "$HERE/install.sh" ] && [ -f "$HERE/../packages/ir_learner.yaml" ]; then
  cp "$HERE/install.sh" "$TMP/scripts/"; cp "$HERE/../packages/ir_learner.yaml" "$TMP/packages/"
else
  curl -fsSL "$RAW/scripts/install.sh" -o "$TMP/scripts/install.sh"
  curl -fsSL "$RAW/packages/ir_learner.yaml" -o "$TMP/packages/ir_learner.yaml"
fi
pct exec "$CTID" -- mkdir -p /root/ha-ir-learner/scripts /root/ha-ir-learner/packages
pct push "$CTID" "$TMP/scripts/install.sh" /root/ha-ir-learner/scripts/install.sh --perms 755
pct push "$CTID" "$TMP/packages/ir_learner.yaml" /root/ha-ir-learner/packages/ir_learner.yaml
pct exec "$CTID" -- env ${HA_NO_RESTART:+HA_NO_RESTART=1} bash /root/ha-ir-learner/scripts/install.sh
