# WOM-Pi

An Amiga-inspired retro personal computing environment designed for the Raspberry Pi.

## Overview

WOM-Pi combines the visual charm of late-1980s personal computing with modern functionality. The project features bespoke pixel artwork, interactive environments and a unified retro desktop.

## Planned Features

- **Hi-Fi:** Interactive music player, vinyl collection, cassette playlists and internet radio.
- **Cinema:** Personal film and video library.
- **Arcade:** Retro gaming through RetroArch.
- **Writing:** Personal word-processing environment.
- **Diary:** Digital journal with multimedia support.
- **Recorder:** Audio recording and management.
- **Time Capsule:** Preserve memories for future dates.
- **Library:** Personal book and document collection.
- **Internet:** Web browsing.
- **Files:** Personal file management.
- **Settings:** System configuration and maintenance.

## Technology Stack

- Python 3.13
- Godot 4
- GDScript
- Raspberry Pi OS (64-bit)
- Pillow
- SQLite (planned)
- PySide6 (planned)
- VLC (planned)
- RetroArch (planned)
- pytest
- Ruff
- Git and GitHub Actions

## Visual Design

- Amiga-inspired graphical interface.
- Custom 32-colour palette.
- 640 × 512 system interface.
- 320 × 256 interactive room artwork.
- Custom pixel-art application icons.
- Cozette typography.
- Nearest-neighbour image scaling.

## Project Structure

```text
wom-pi/
├── frontend/       # Godot interface and artwork
├── scripts/        # Development and launch utilities
├── src/wom_pi/     # Python application backend
├── tests/          # Automated tests
├── .github/        # Continuous integration
├── pyproject.toml
└── README.md
```

## Development Setup

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -e ".[dev]"
python -m pip install pillow
```

## Running the Frontend

Open `frontend/project.godot` using Godot 4 and run the project.

On Raspberry Pi, use:

```bash
./scripts/run_frontend.sh
```

## Testing

```bash
python -m pytest
ruff check .
ruff format --check .
```

## Development Status

Version: 0.1.0

Currently in active development.

### Completed

- Python project foundation
- Automated testing infrastructure
- GitHub Actions continuous integration
- Godot frontend foundation
- Animated startup screen
- Interactive desktop launcher
- Shared colour palette
- Reusable retro interface theme
- Custom application icons

### In Progress

- Interactive hi-fi environment
- Music playback and library management
- Raspberry Pi deployment and performance optimisation

