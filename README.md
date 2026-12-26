<div align="center">

# Siri Voxtype

**React Bits Strands, locally adapted into a voice-reactive Voxtype HUD for Omarchy Quattro.**

Transparent, cardless, theme-aware, and rendered directly inside the existing Omarchy shell.

![Siri Voxtype preview](preview.png)

*The full React Bits flow, rendered natively in the Omarchy shell.*

[![License: MIT](https://img.shields.io/badge/License-MIT-3daee9.svg)](LICENSE)
[![Omarchy](https://img.shields.io/badge/Omarchy-Quattro-50fa7b.svg)](https://omarchy.org)
[![Version](https://img.shields.io/badge/version-1.0.2-fab387.svg)]()

[Features](#features) · [Install](#install) · [Voice response](#voice-response) ·
[Configure](#configure) · [Update](#update) · [Remove](#remove) ·
[How it works](#how-it-works)

</div>

Fork of [Sh3nron/omarchy-aura-voxtype-hud](https://github.com/Sh3nron/omarchy-aura-voxtype-hud) (MIT),
renamed to `eduardo.siri-voxtype`. Differences from upstream: it installs from a symlink to a normal
clone, setup no longer restarts the Omarchy shell, and the audio and config ids no longer shadow the
surface properties they feed (on some Qt versions that left the HUD without audio or settings).

---

## Features

- **The real flow** — uses the exact upstream Strands shader mathematics, acquired from React Bits and compiled locally during setup.
- **Speech-aware, not syllable-driven** — a gated envelope moves smoothly from a subdued listening state into the original flow without making the strands flap like a waveform.
- **Graceful lifecycle** — recording fades in, natural pauses are bridged for two seconds, longer silence settles toward idle, and transcription completion fades away over 800 ms.
- Omarchy theme colors update live; the React Bits orange, purple, and cyan demo palette is one setting away.
- Recording, streaming, and transcription states are automatic. The HUD disappears at idle and stops rendering frames.
- The 640×480 transparent canvas follows the focused monitor, sits in its lower quarter, and never captures input.
- Optional glass-ball rendering adds edge refraction and dispersion.
- No second Quickshell process, `sudo`, or changes below `/usr/share`.
- The public plugin contains no React Bits source or generated port.

## Requirements

- Omarchy Quattro with shell plugin support
- Voxtype 1.0.1 or newer, including `/usr/bin/voxtype-audio-bridge`
- Qt 6 / Quickshell supplied by Omarchy
- `curl`, `sha256sum`, and network access to `raw.githubusercontent.com` during setup

## Install

```sh
git clone https://github.com/osszoi/omarchy-siri-voxtype.git
cd omarchy-siri-voxtype
ln -s "$PWD" ~/.config/omarchy/plugins/eduardo.siri-voxtype
omarchy-shell shell rescanPlugins
./setup.sh --yes
```

Setup downloads a pinned React Bits Strands registry artifact and its license directly from the upstream repository, verifies both SHA-256 hashes, converts the shaders for Qt, and compiles them under `~/.local/state/siri-voxtype/`. It then creates timestamped backups, disables only Voxtype's stock OSD, enables this plugin, and restarts Voxtype.

To install with the original React Bits demo palette instead of the community theme-aware default:

```sh
./setup.sh --palette original
```

Preview setup without changing anything:

```sh
./setup.sh --dry-run --yes
```

## Voice response

Press and hold F9 as usual. Before speech, it keeps the strands restrained but visibly alive. The first detected words ease the effect into the original React Bits motion. A two-second speech gate carries the full flow naturally across pauses between phrases; sustained silence then settles it back toward the listening state. Releasing F9 starts transcription and ends with a soft 800 ms fade instead of removing the surface abruptly.

Raw microphone amplitude never bends the geometry directly. Voice activity controls a smoothed flow envelope, which prevents individual syllables from opening and closing the strands like lips.

## Configure

Edit `~/.config/voxtype/siri-voxtype.json`. Changes reload live.

`paletteMode` accepts:

- `omarchy` — maps the active theme's `orange`, `magenta`, and `cyan` tokens. This is the default.
- `original` — uses `#F97316`, `#7C3AED`, and `#06B6D4`.
- `custom` — uses the `colors` array, with one to eight `#RRGGBB` values.

The familiar control surface is available: `count`, `speed`, `amplitude`, `waviness`, `thickness`, `glow`, `taper`, `spread`, `hueShift`, `intensity`, `saturation`, `opacity`, `scale`, `glass`, `refraction`, `dispersion`, and `glassSize`.

Voice behavior is controlled by `audioResponse`, `voiceHangMs`, `flowAttackMs`, `flowReleaseMs`, `idleMotion`, and `idleBrightness`. Invalid values fall back safely to the shipped defaults.

## Update

```sh
git pull
./setup.sh --yes
omarchy restart shell
```

Your existing HUD configuration is left untouched.

## Remove

Run the uninstaller before removing the link:

```sh
./uninstall.sh
rm ~/.config/omarchy/plugins/eduardo.siri-voxtype
```

Uninstall restores the pre-install value of `[osd].enabled` when that setting still belongs to this plugin, removes all locally downloaded and generated React Bits files, backs up the customized HUD configuration, disables the plugin, and restarts Voxtype and Omarchy shell. Backups remain under `~/.local/state/siri-voxtype/`.

## Troubleshooting

**Both HUDs appear:** rerun `setup.sh`; Voxtype's `[osd].enabled` must be `false` while this plugin owns presentation.

**No HUD appears:** confirm `voxtype status`, `/usr/bin/voxtype-audio-bridge`, `~/.local/state/siri-voxtype/generated/strands.frag.qsb`, and `omarchy plugin list --json`. Then rerun `setup.sh --yes`.

**The plugin fails to load:** validate it with:

```sh
omarchy plugin validate ~/.config/omarchy/plugins/eduardo.siri-voxtype
/usr/lib/qt6/bin/qmllint -I /usr/share/omarchy/shell ~/.config/omarchy/plugins/eduardo.siri-voxtype/*.qml
```

## Visual reference and licensing

The renderer is David Haz's [React Bits Strands](https://reactbits.dev/animations/strands). React Bits' license restricts redistribution of components and ported versions, so this repository contains neither the component nor generated Qt shaders. Each user acquires a pinned copy directly from the upstream repository and creates the Qt adaptation locally. React Bits remains under its upstream license; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## How it works

It runs as a lightweight service inside the existing Omarchy Quickshell process. It watches Voxtype's state file, reads normalized microphone frames from `voxtype-audio-bridge`, and renders a transparent input-free layer on the focused monitor.

Setup downloads an immutable Strands registry artifact directly from the upstream repository and verifies its SHA-256 hash. The included source-free converter extracts the upstream shaders, changes only the Qt shader ABI and coordinate plumbing, and compiles local `.qsb` packages. Neither the downloaded source nor generated shaders are committed to this repository.

## License

MIT — see [LICENSE](LICENSE).
