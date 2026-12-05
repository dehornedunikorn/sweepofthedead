# Bunker Survival

A Godot 4 project for an isometric zombie-apocalypse survival game targeting Android and PC (Steam).

## Current status
Early foundation only. This repository has been repurposed from the previous DEAD SWEEP prototype. The previous files are no longer part of the current `main` tree; Git history remains available.

## Requirements
- Godot 4.x (standard desktop editor; no paid plugins)
- Android export templates for APK/AAB builds
- PC export preset to be added after the core loop is stable

## Run
Open this folder in Godot 4 and run `scenes/main.tscn`.

## Development rules
- Be realistic: never report unimplemented or untested work as complete.
- The user does not perform development tasks; deliver a finished game for them to play.
- Keep a durable conversation and decision log in `docs/CONVERSATION_LOG.md`.
- Use raster assets only (PNG/WebP); no SVG. Do not introduce new bespoke art assets without approval.
- Prefer free tools and assets.
- Android APK and Steam-ready PC build are final targets.

See [the project specification](docs/PROJECT_SPEC.md), [development log](docs/DEVLOG.md), and [conversation log](docs/CONVERSATION_LOG.md).
