# ✍️ SwiftUI WritingPenApp

A beautiful, cross-platform SwiftUI component that creates smooth handwriting animation effects. 
Perfect for adding elegant text reveals, signature animations, or creative writing effects to your iOS and macOS applications.

![Platform](https://img.shields.io/badge/Platform-iOS-blue) 
![Platform](https://img.shields.io/badge/Platform-iPadOs-blue) 
![Platform](https://img.shields.io/badge/Platform-macOS-blue) 
![Swift](https://img.shields.io/badge/Swift-6.0-orange)
![Async/Await](https://img.shields.io/badge/Concurrency-Async%2FAwait-green)

## 📱 Screenshots

<div align="center">
  <img src="./ScreenShoots/light.png" width="40%" />
  <img src="./ScreenShoots/dark.gif" width="40%" /> <br/>
  <img src="./ScreenShoots/macos.png" width="80%" />
</div>

## 🎬 Features

- ✨ **Smooth Writing Animation** - Realistic pen stroke animations
- 📱 **Universal Support** - Works seamlessly on iOS and macOS
- 🎨 **Fully Customizable** - Adjust colors, stroke widths, and timing
- 🔠 **Any Font Support** - Use system fonts or custom fonts
- ⚡ **Performance Optimized** - Built with SwiftUI and Core Graphics

## 🚀 Installation

1. Clone the repository:

```bash
git clone https://github.com/karkadi/WritingPenApp.git
```

2. Open the project in Xcode:

```bash
cd WritingPenApp
open WritingPenApp.xcodeproj
```

## Project Structure

```
WritingPenApp/
├── Sources/
|   |-----App/                   # App entry point and configuration
|   ├──---Core/                  # Core application components
|   |      |-----Utils/          # Helpers and extensions
|   |      └-----Models/         # Data models
|   |-----Views/                 # App Views
|   └-----Resources
|          |-------Assets.xcassets
|          |---------AccentColor.colorset
|          |---------AppIcon.appiconset
|          |---------pen.imageset
|          |---------svgAsset.dataset
|          |-------Fonts/        # Data models
|          └─------Svg/          # Svg files
│
```

### Directory Overview

- **App**: Application lifecycle and main app structure
- **Core**: Foundation layer containing models, services, and utilities
- **Views**: (SwiftUI presentation)
- **Resources**: Assets, colors, and app icons
           
### PlatformFont

The library uses a platform-agnostic font type:
- **iOS**: `UIFont`
- **macOS**: `NSFont`


## 📋 Requirements

- **iOS** 18.0+ / **macOS** 26.0+
- **Xcode** 26.0+
- **Swift** 6.0+

## 🏗️ Architecture

The library is built using:
- **SwiftUI** for the UI framework
- **Core Graphics** for path manipulation
- **Core Text** for text-to-path conversion
- **Platform-agnostic design** for cross-platform compatibility

### Key Components

1. **Path Generation**: Converts text to `CGPath` using Core Text
2. **Path Trimming**: Uses SwiftUI's `trimmedPath` for animation
3. **Pen Tracking**: Calculates current pen position for realistic effects
4. **Auto-scaling**: Automatically fits text to available space


## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request. 

## 📄 License

This project is licensed under the MIT License - see the [LICENSE.md](LICENSE.md) file for details.

## 🙏 Acknowledgments

- Inspired by handwriting animation techniques
- Built with SwiftUI's powerful graphics capabilities
- Cross-platform compatibility using platform-agnostic APIs
- SVG rendering powered by [SVGView](https://github.com/exyte/SVGView) from Exyte
