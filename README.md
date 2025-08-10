# Book summaries (iOS)

Native SwiftUI EPUB reader with AI summaries.

## Features
- Pick iCloud Drive folder and scan for DRM‑free EPUBs
- Read with Readium (EPUB navigator) — persists last position
- Generate summaries via Google Gemini API
- SwiftData for local storage

## Build
- Open `Book sumarries.xcodeproj` in Xcode 16+
- Run on iOS 18 simulator or device
- If you see linker errors for Readium HTTP server, ensure product `ReadiumAdapterGCDWebServer` is added to the app target (Frameworks & Embedded Content)

## Readium
- Using `swift-toolkit` (Readium 3.x)
- Files: `ReadiumSupport.swift`, `ReadiumBookReader.swift`
- We avoid deprecated APIs; locator persisted via `Locator.jsonString`

## Notes
- No sync yet; local only
- Summaries use a user‑provided Gemini API key via Settings

## License
Local development project. 