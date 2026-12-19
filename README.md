# Negoro Hard

Soft-surface client script for **Steal An Egg** (Roblox).

Three features only. Everything starts **OFF**. Circular floating red **X** bubble — drag anywhere, tap to open the panel.

## Features

- **Anti-Ragdoll** — soft velocity damp + force-object wipe (no CFrame snap)
- **Anti-AFK** — rare VirtualUser click with wide random window
- **Instant Prompt** — sets `HoldDuration = 0` only, fires with human-like delay

## Usage

1. Open any executor that supports `fireproximityprompt` (Delta, Wave, Fluxus, etc.).
2. Paste the full script and execute.
3. A red **X** appears on screen. Drag it where you want. Tap it to open the three toggles.
4. Turn on only the features you need. Leave the rest off.

## Resistance notes

- No hard position correction
- Throttled Heartbeat checks with random gaps
- No MaxActivationDistance or LineOfSight changes
- All connections created/destroyed with the toggle
- Features start disabled

## Requirements

- Roblox executor with `fireproximityprompt` global
- Steal An Egg (or similar proximity-prompt egg game)

## License

Private use. Do not redistribute as your own.