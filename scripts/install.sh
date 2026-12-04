#!/usr/bin/env bash
# ha-ir-learner installer - https://github.com/jwklijnsma/ha-ir-learner
#
# Puts packages/ir_learner.yaml into your Home Assistant config, enables
# packages in configuration.yaml, checks the config and restarts Home Assistant.
# Works for Home Assistant Container (Docker or Podman) and Core installs.
# Rolls back when the config check fails.
#
#   bash install.sh                      # find the config dir by itself
#   bash install.sh /path/to/ha/config   # or name it
#   HA_NO_RESTART=1 bash install.sh      # install and check, don't restart
#
# One-liner:
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/jwklijnsma/ha-ir-learner/main/scripts/install.sh)"
set -euo pipefail

REPO_RAW="${HA_IR_LEARNER_RAW:-https://raw.githubusercontent.com/jwklijnsma/ha-ir-learner/main}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || echo .)"

say()  { printf '>> %s\n' "$*"; }
die()  { printf '!! %s\n' "$*" >&2; exit 1; }

# --- container runtime and Home Assistant container ------------------------
RT=""
for r in docker podman; do
  command -v "$r" >/dev/null 2>&1 && "$r" ps >/dev/null 2>&1 && { RT=$r; break; }
done
CT=""
if [ -n "$RT" ]; then
  CT=$("$RT" ps --format '{{.Names}} {{.Image}}' 2>/dev/null \
        | awk 'tolower($0) ~ /home-?assistant/ {print $1; exit}' || true)
fi

# --- config dir --------------------------------------------------------------
CFG="${1:-${HA_CONFIG:-}}"
if [ -z "$CFG" ] && [ -n "$CT" ]; then
  # the host side of the container's /config mount
  CFG=$("$RT" inspect "$CT" --format '{{range .Mounts}}{{if eq .Destination "/config"}}{{.Source}}{{end}}{{end}}' 2>/dev/null || true)
fi
if [ -z "$CFG" ]; then
  for d in /config /root/home-assistant/config /root/.homeassistant /home/homeassistant/.homeassistant \
           /srv/homeassistant/config /opt/homeassistant/config /var/lib/docker/volumes/hass_config/_data; do
    [ -f "$d/configuration.yaml" ] && { CFG=$d; break; }
  done
fi
[ -n "$CFG" ] && [ -f "$CFG/configuration.yaml" ] || die "Home Assistant config dir not found; run: $0 /path/to/config"
say "Home Assistant config: $CFG${CT:+ (container $CT via $RT)}"

# --- package file --------------------------------------------------------------
TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT
if [ -f "$HERE/../packages/ir_learner.yaml" ]; then
  cp "$HERE/../packages/ir_learner.yaml" "$TMP"
else
  say "downloading packages/ir_learner.yaml"
  curl -fsSL "$REPO_RAW/packages/ir_learner.yaml" -o "$TMP"
fi
grep -q 'ir_learner_capture' "$TMP" || die "package file looks wrong"

TS=$(date +%Y%m%d-%H%M%S)
cp -a "$CFG/configuration.yaml" "$CFG/configuration.yaml.bak-$TS"
PREV=""
[ -f "$CFG/packages/ir_learner.yaml" ] && { PREV="$CFG/packages/ir_learner.yaml.bak-$TS"; cp -a "$CFG/packages/ir_learner.yaml" "$PREV"; }
mkdir -p "$CFG/packages"
install -m 0644 "$TMP" "$CFG/packages/ir_learner.yaml"
say "wrote $CFG/packages/ir_learner.yaml"

rollback() {
  cp -a "$CFG/configuration.yaml.bak-$TS" "$CFG/configuration.yaml"
  if [ -n "$PREV" ]; then mv "$PREV" "$CFG/packages/ir_learner.yaml"; else rm -f "$CFG/packages/ir_learner.yaml"; fi
}

# --- enable packages -----------------------------------------------------------
if grep -qE '^[[:space:]]+packages:' "$CFG/configuration.yaml"; then
  say "packages already enabled: $(grep -E '^[[:space:]]+packages:' "$CFG/configuration.yaml" | head -1 | sed 's/^ *//')"
  grep -qE '^[[:space:]]+packages:.*!include_dir_(merge_)?named[[:space:]]+packages' "$CFG/configuration.yaml" \
    || say "note: packages: points somewhere else - make sure it includes $CFG/packages"
elif grep -qE '^homeassistant:[[:space:]]*$' "$CFG/configuration.yaml"; then
  sed -i '/^homeassistant:[[:space:]]*$/a\  packages: !include_dir_named packages' "$CFG/configuration.yaml"
  say "added 'packages: !include_dir_named packages' under homeassistant:"
else
  printf '\nhomeassistant:\n  packages: !include_dir_named packages\n' >> "$CFG/configuration.yaml"
  say "added a homeassistant: packages block"
fi

# --- check the config ----------------------------------------------------------
check() {
  if [ -n "$CT" ]; then
    "$RT" exec "$CT" python -m homeassistant --script check_config -c /config
  elif command -v hass >/dev/null 2>&1; then
    hass --script check_config -c "$CFG"
  elif [ -x /srv/homeassistant/bin/hass ]; then
    /srv/homeassistant/bin/hass --script check_config -c "$CFG"
  else
    say "no way to run the config check found - skipping it"; return 0
  fi
}
say "checking the configuration"
OUT=$(check 2>&1) || { echo "$OUT"; rollback; die "config check failed - rolled back"; }
if grep -iE 'ir.?learn' <<< "$OUT" | grep -qi error; then
  echo "$OUT"; rollback; die "the package has errors - rolled back"
fi
grep -i error <<< "$OUT" && say "(errors above are from other parts of your config, not from ha-ir-learner)"

# --- restart -------------------------------------------------------------------
if [ -n "${HA_NO_RESTART:-}" ]; then
  say "HA_NO_RESTART set - restart Home Assistant yourself"
else
  unit=$(systemctl list-units --type=service --no-legend 2>/dev/null \
          | awk 'tolower($1) ~ /^home-?assistant(@.*)?\.service$/ {print $1; exit}' || true)
  if [ -n "$unit" ]; then
    say "restarting $unit"; systemctl restart "$unit"
  elif [ -n "$CT" ]; then
    say "restarting container $CT"; "$RT" restart "$CT" >/dev/null
  else
    say "restart Home Assistant yourself (Settings > System > Restart)"
  fi
fi
say "DONE - open Settings > Devices & services > Helpers and search for 'IR'"
