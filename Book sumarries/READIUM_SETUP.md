# Readium Integration Setup Guide

## Step 1: Add Readium Package in Xcode

1. Open `Book sumarries.xcodeproj` in Xcode
2. Go to **File → Add Package Dependencies**
3. Enter URL: `https://github.com/readium/swift-toolkit`
4. Choose the latest version (recommended)
5. Add these products to your target:
   - `ReadiumShared`
   - `ReadiumStreamer` 
   - `ReadiumNavigator`

## Step 2: Uncomment Readium Code

After adding the package, uncomment the following imports and code:

### In `Item.swift` (DataModels):
```swift
import ReadiumShared
```

### In `EPUBScanner.swift`:
```swift
import ReadiumShared
import ReadiumStreamer

private let streamer = Streamer()
```
- Uncomment the full Readium implementation in `extractEPUBMetadata()`
- Uncomment the `createPublication()` helper method

### In `ReadiumBookReader.swift`:
```swift
import ReadiumShared
import ReadiumNavigator
import ReadiumStreamer
```
- Uncomment the navigator properties and setup code
- Uncomment the `EPUBNavigatorDelegate` extension

## Step 3: Test with Real EPUB Files

1. Place some DRM-free EPUB files in an iCloud Drive folder
2. Launch the app and select that folder in Settings
3. Tap "Scan" to discover the books
4. Open a book to test the Readium reader

## Features You'll Get

✅ **Proper EPUB parsing** with metadata extraction  
✅ **Real book covers** from EPUB files  
✅ **Table of contents** support  
✅ **Precise reading positions** with Readium locators  
✅ **Professional reading experience** with all EPUB features  
✅ **Theme customization** (light/dark/sepia)  
✅ **Typography controls** (font size, line height)  
✅ **Accessibility** support built into Readium  

## Troubleshooting

- **Build errors**: Make sure all Readium products are added to your target
- **Runtime crashes**: Ensure EPUB files are valid and not DRM-protected
- **Missing covers**: Some EPUBs don't have embedded cover images
- **Position not saving**: Check that the locator JSON is being properly encoded

## Next Steps

Once Readium is integrated, you can:
- Test with various EPUB formats
- Customize the reading experience further
- Add bookmarks and highlights
- Implement search functionality
- Add text-to-speech features 