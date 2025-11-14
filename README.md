# CSV Tool

A lightweight macOS CSV editor with a terminal-style interface built with Swift and SwiftUI.

## Features

- Native macOS app using SwiftUI
- Dark terminal-style interface with monospaced font
- Proper CSV parsing with support for quoted fields and various line endings (CRLF, LF, CR)
- RFC-compliant CSV handling
- Editable grid view

## Building

```bash
swift build -c release
cp .build/arm64-apple-macosx/release/CSVTool CSVTool.app/Contents/MacOS/CSVTool
```

## Requirements

- macOS 13.0+
- Swift 5.9+

## Version

Current version: 1.2

## License

MIT
