# Credits — HAAVK // BABEL (`haavk-babel`)

## Theme Definition

| Item | Origin | License |
| :--- | :--- | :--- |
| `manifest.json`, `tokens.json` (BWL-inspired OLED void + cyan/magenta cyberpunk palette & tokens) | Original work by Iris-change | MIT |
| `shaders/live.glsl`, `shaders/live.hlsl` (cyber-cyan/magenta refraction drift, 3D tilted HUD ring, conduits, spire beacons, red Luna Detection Arrow streak, `#2BE4FF` cursor halo) | Original work by Iris-change | MIT |
| `assets/logo.txt` (high-resolution Unicode Braille HAAVK official emblem) | Derived from official *Delta Force* `logo1.png` for non-commercial fan theming | Fan Tribute |
| `assets/wallpaper.png` (`2560x1440` procedural `#030812` hex telemetry matrix + full-bleed Sobel holographic Tower of Babel with cyan/magenta bloom & watermark) | Derived from official *Delta Force* artwork (`playdeltaforce.com`) for non-commercial fan theming | Fan Tribute (see notice below) |

## Official Source Material & Community Distribution Notice

`assets/wallpaper.png` and `assets/logo.txt` adapt official *Delta Force* artwork (`zy_nor1.jpg`, `logo1.png` from `https://www.playdeltaforce.com/act/wikimap/index.html`) for non-commercial fan tribute theming, paired with a procedurally generated `#030812` hex telemetry matrix and Sobel cyan/magenta holographic grading.

> **Community Gallery Note**: If submitting to a strict open-source-only index such as `nerv-base/kiseki-themes`, replace `assets/wallpaper.png` and `assets/logo.txt` with original or CC0 assets or verify the gallery's fan-tribute policy first.

## Fonts

This pack **does not** bundle any font binaries. `tokens.json#typography` references Kiseki Font Catalog IDs only:

| Font ID | Upstream Family | Upstream License |
| :--- | :--- | :--- |
| `jetbrains-mono-nf` | JetBrains Mono Nerd Font | SIL Open Font License 1.1 |
| `maple-mono-nf-cn` | Maple Mono NF CN | SIL Open Font License 1.1 |

## Shader Lineage

Both `shaders/live.glsl` and `shaders/live.hlsl` are written from scratch for Kiseki Terminal v2's parameterized single-template pipeline. All colors, opacities, and timing parameters (`arrowPeriodSec`, `beaconPeriodSec`, `flowPeriodSec`, `ringPeriodSec`, `driftPeriodSec`, etc.) are injected via `KISEKI_*` compile-time macros, and all `smoothstep` edge pairs are strictly ordered low → high.
