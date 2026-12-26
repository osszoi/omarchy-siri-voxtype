#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
fixture="$(mktemp -d "${TMPDIR:-/tmp}/siri-voxtype-lifecycle.XXXXXX")"
trap 'rm -rf -- "$fixture"' EXIT

export HOME="$fixture/home"
export SIRI_TEST_LOG="$fixture/commands.log"
export SIRI_VOXTYPE_STATE_DIR="$HOME/.local/state/siri-voxtype"
export PATH="$ROOT/tests/mocks:$PATH"
export SIRI_STRANDS_SOURCE_FILE="$ROOT/tests/fixtures/strands-shape.json"
export SIRI_STRANDS_LICENSE_FILE="$ROOT/tests/fixtures/upstream-license.txt"
export SIRI_STRANDS_SHA256="$(sha256sum "$SIRI_STRANDS_SOURCE_FILE" | awk '{print $1}')"
export SIRI_STRANDS_LICENSE_SHA256="$(sha256sum "$SIRI_STRANDS_LICENSE_FILE" | awk '{print $1}')"
plugin="$HOME/.config/omarchy/plugins/eduardo.siri-voxtype"
mkdir -p "$plugin" "$HOME/.config/voxtype"
cp -a "$ROOT/." "$plugin/"
chmod +x "$plugin/setup.sh" "$plugin/uninstall.sh"

config="$HOME/.config/voxtype/config.toml"
printf '%s\n' \
  'state_file = "auto"' \
  'engine = "whisper"' \
  '' \
  '[osd]' \
  'enabled = true' \
  'frontend = "quickshell"' \
  '' \
  '[status]' \
  'icon_theme = "emoji"' > "$config"

"$plugin/setup.sh" --yes --palette original
grep -q '^enabled = false$' "$config"
grep -q '^frontend = "quickshell"$' "$config"
grep -q '"paletteMode": "original"' "$HOME/.config/voxtype/siri-voxtype.json"
[[ $(sed -n '1p' "$SIRI_VOXTYPE_STATE_DIR/install-state") == true ]]
[[ -s "$SIRI_VOXTYPE_STATE_DIR/generated/strands.frag.qsb" ]]
[[ -s "$SIRI_VOXTYPE_STATE_DIR/upstream/LICENSE.md" ]]

# A repeated setup must retain the first install's restoration baseline.
"$plugin/setup.sh" --yes --palette omarchy
[[ $(sed -n '1p' "$SIRI_VOXTYPE_STATE_DIR/install-state") == true ]]

"$plugin/uninstall.sh" --yes
grep -q '^enabled = true$' "$config"
grep -q '^frontend = "quickshell"$' "$config"
[[ ! -e "$HOME/.config/voxtype/siri-voxtype.json" ]]
[[ ! -e "$SIRI_VOXTYPE_STATE_DIR/generated" ]]
[[ ! -e "$SIRI_VOXTYPE_STATE_DIR/upstream" ]]
grep -q 'omarchy plugin enable eduardo.siri-voxtype' "$SIRI_TEST_LOG"
grep -q 'omarchy plugin disable eduardo.siri-voxtype' "$SIRI_TEST_LOG"

echo "Lifecycle checks passed."
