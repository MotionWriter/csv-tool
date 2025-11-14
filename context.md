# CSV Tool

A minimal, terminal-styled CSV editor for macOS built with Swift and SwiftUI.

## Overview

CSV Tool is a lightweight native macOS app for viewing and editing CSV files with a clean, terminal-like interface. It provides a simple grid view with inline editing while keeping files as standard CSV (no color metadata or proprietary formats).

## Features

- **Terminal-style UI**: Dark background, monospace font, subtle row striping
- **Inline editing**: Click any cell to edit directly
- **Standard CSV**: Files remain plain CSV on disk
- **Document-based**: Native macOS `File > Open…` / `Save` behavior
- **Fixed-width columns**: Prevents horizontal sprawl from long text

## Architecture

- **CSVModel.swift**: Core data model (`CSVDocumentModel`) and CSV parser/serializer (`CSVCodec`)
- **CSVGridView.swift**: SwiftUI grid view with editable cells
- **CSVFileDocument.swift**: FileDocument wrapper for open/save integration
- **main.swift**: App entry point using DocumentGroup

## Building

```bash
swift build -c release
cp .build/arm64-apple-macosx/release/CSVTool CSVTool.app/Contents/MacOS/CSVTool
```

Then double-click `CSVTool.app` to launch.

## Design Goals

- **Minimal**: No features beyond viewing and editing a grid
- **Native**: Uses SwiftUI and macOS document APIs
- **Visual clarity**: Terminal aesthetic for easy scanning without overwhelming UI

## Notes

- Cell width is fixed at 260px to avoid horizontal expansion
- Parser handles Unix (`\n`) and Windows (`\r\n`) line endings
- Colors are view-only; never saved to CSV files
