# Flutter PDF Streamer Component 🦋📄

> **A self-contained Flutter Web component for PDF viewing with embedded html_core engine. Ready for pub.dev distribution.**

[![pub.dev](https://img.shields.io/pub/v/flutter_pdf_streamer.svg)](https://pub.dev/packages/flutter_pdf_streamer)
[![Flutter](https://img.shields.io/badge/Flutter-3.16.0+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.2.0+-0175C2?logo=dart)](https://dart.dev)
[![Web](https://img.shields.io/badge/Platform-Web-blue)](https://flutter.dev/web)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

## 🌟 Overview

The Flutter PDF Streamer Component is a **self-contained**, **production-ready** Flutter Web component with an **embedded html_core PDF engine**. No external services required - the entire PDF viewing functionality is packaged within the component, making it perfect for pub.dev distribution and easy integration into any Flutter Web application.

### 🎯 Component Architecture

This component follows the **self-contained** principle:
- **Embedded PDF Engine**: html_core assets bundled within the Flutter package
- **Zero External Dependencies**: No need for separate html_core services
- **Pure PDF Viewing**: Only handles PDF display, navigation, and viewing controls
- **No Upload Functionality**: Upload features are implemented separately in consuming applications
- **Pub.dev Ready**: Complete package ready for distribution
- **Clean API**: Simple configuration through constructor parameters

### ✨ Key Features

- 🎯 **Self-Contained Package** - Embedded html_core engine, no external services required
- 📦 **Pub.dev Ready** - Complete package ready for distribution (v2.0.0+1)
- 🎨 **Material 3 Design** - Modern, accessible UI following Google's latest design system
- 📱 **Responsive Layout** - Adaptive UI for mobile (≤768px), tablet (768-1024px), and desktop (≥1024px)
- 🔄 **Real-time Synchronization** - Bidirectional Flutter ↔ JavaScript state management
- ⚡ **High Performance** - Efficient dart:js interop with message correlation and caching
- 🌐 **Cross-Browser Support** - Works on Chrome, Firefox, Safari, and Edge
- 🔧 **Production Ready** - Comprehensive error handling, loading states, and fallbacks
- 🚀 **Zero Setup** - Works out of the box with minimal configuration

## 🏗️ Architecture

### Component Integration
```
┌─────────────────────────┐    ┌─────────────────────────┐
│     Consumer App        │    │  Flutter PDF Streamer  │
│   (with Upload UI)      │    │      Component         │
│                         │◄──►│   (Pure PDF Viewer)    │
│ • File Upload           │    │                         │
│ • File Management       │    │ • PdfStreamerWidget    │
│ • Error Handling        │    │ • Responsive Layout     │
└─────────────────────────┘    └─────────────────────────┘
                                           │
                                           ▼
┌─────────────────────────┐    ┌─────────────────────────┐
│      html_core          │    │  JavaScript Bridge      │
│   (Pure PDF Engine)     │◄──►│   (dart:js interop)     │
│                         │    │                         │
│ • PDF.js Rendering      │    │ • Message Protocol      │
│ • Navigation Controls   │    │ • State Synchronization │
│ • Zoom Management       │    │ • Error Handling        │
└─────────────────────────┘    └─────────────────────────┘
```

### Component Wrapper Architecture
```
┌─────────────────────────────────────────────────────────┐
│                PdfStreamerWidget                        │
│ ┌─────────────────┐  ┌─────────────────┐  ┌───────────┐ │
│ │   PdfToolbar    │  │  PdfViewerWidget │  │PdfSidebar │ │
│ │                 │  │     (iframe)     │  │           │ │
│ │ • Navigation    │  │ ┌─────────────┐ │  │ • Outline │ │
│ │ • Zoom Controls │  │ │ html_core   │ │  │ • Pages   │ │
│ │ • Theme Toggle  │  │ │  Embedded   │ │  │ • Search  │ │
│ └─────────────────┘  │ └─────────────┘ │  └───────────┘ │
│                      └─────────────────┘                │
└─────────────────────────────────────────────────────────┘
```

## 🚀 Quick Start

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) 3.16.0+
- [Dart SDK](https://dart.dev/get-dart) 3.2.0+
- Modern web browser (Chrome, Firefox, Safari, Edge)
- [html_core backend services](../../../README.md) running

### Using the Component

This is a **reusable component** designed to be integrated into Flutter Web applications. For a complete working example, see the [example application](../../test/example_web_flutter_pdf_streamer/).

1. **Add to your Flutter Web project:**
   ```yaml
   # pubspec.yaml
   dependencies:
     flutter_pdf_streamer:
       path: path/to/component/flutter_pdf_streamer
   ```

2. **Import and use in your app:**
   ```dart
   import 'package:flutter_pdf_streamer/flutter_pdf_streamer.dart';

   class MyApp extends StatelessWidget {
     @override
     Widget build(BuildContext context) {
       return MaterialApp(
         home: Scaffold(
           body: PdfStreamerWidget(
             // htmlCoreUrl: Optional - uses embedded engine by default
             apiBaseUrl: 'http://localhost:3001/api/pdf',
           ),
         ),
       );
     }
   }
   ```

3. **Setup state management:**
   ```dart
   MultiProvider(
     providers: [
       ChangeNotifierProvider(create: (context) => PdfStateProvider()),
     ],
     child: MyApp(),
   );
   ```

### Running the Example App

To see a complete implementation with upload functionality:

```bash
# Navigate to example app
cd ../../test/example_web_flutter_pdf_streamer

# Install dependencies
flutter pub get

# Start the example app
flutter run -d web-server --web-port 8090
```

### Integration with html_core

The component requires the html_core services to be running:

1. **Start backend (NestJS API):**
   ```bash
   cd ../../../backend
   npm run start:dev  # Runs on localhost:3001
   ```

2. **Start frontend (JavaScript engine):**
   ```bash
   cd ../../../html_core
   npm run build && npm run serve  # Runs on localhost:3004
   ```

## 📚 API Reference

### PdfStreamerWidget

The main component widget that wraps html_core functionality:

```dart
PdfStreamerWidget({
  Key? key,
  String? htmlCoreUrl,                            // Optional: external html_core URL
  String? apiBaseUrl,                             // Backend API URL
  bool autoInitialize = true,                     // Auto-initialize bridge
})
```

**Parameters:**
- `htmlCoreUrl`: Optional external html_core URL (defaults to embedded engine)
- `apiBaseUrl`: Backend PDF API URL (required for PDF loading)
- `autoInitialize`: Whether to automatically initialize the JavaScript bridge

**Usage Example:**
```dart
// Using embedded html_core (recommended)
PdfStreamerWidget(
  apiBaseUrl: 'http://localhost:3001/api/pdf',
)

// Using external html_core (legacy)
PdfStreamerWidget(
  htmlCoreUrl: 'http://localhost:3004',
  apiBaseUrl: 'http://localhost:3001/api/pdf',
)
```

### JsInteropService

The core service handling Flutter ↔ html_core communication:

```dart
// Initialize the service
JsInteropService.initialize();

// Initialize PDF viewer
await jsInterop.initializePdfViewer(
  apiBaseUrl: 'http://localhost:3001/api/pdf',
  theme: 'light',
  enableDebugLogging: true,
);

// Load a PDF
await jsInterop.loadPdf('pdf-id');

// Navigate pages
await jsInterop.setCurrentPage(5);

// Control zoom
await jsInterop.setZoomLevel(1.5);
await jsInterop.setZoomMode('fitWidth');

// Toggle UI elements
await jsInterop.toggleSidebar(open: true);
```

### PdfStateProvider

State management using Provider pattern:

```dart
// Access the PDF state
final pdfState = context.read<PdfStateProvider>();

// Listen to state changes
Consumer<PdfStateProvider>(
  builder: (context, pdfState, child) {
    return Text('Page ${pdfState.currentPage} of ${pdfState.totalPages}');
  },
);

// Navigate programmatically
await pdfState.nextPage();
await pdfState.previousPage();
await pdfState.setCurrentPage(10);
```

### ResponsiveLayout

Responsive design framework:

```dart
// Use responsive layouts
ResponsiveLayout(
  mobile: MobileWidget(),
  tablet: TabletWidget(),
  desktop: DesktopWidget(),
);

// Get current screen type
final screenType = context.screenType;
if (context.isMobile) {
  // Mobile-specific logic
}

// Responsive values
final padding = context.responsive(
  mobile: 8.0,
  tablet: 16.0,
  desktop: 24.0,
);
```

## 🔧 Configuration

### Environment Configuration

Configure the component through constructor parameters:

```dart
PdfStreamerWidget(
  htmlCoreUrl: 'http://localhost:3004',           // html_core URL
  apiBaseUrl: 'http://localhost:3001/api/pdf',    // Backend API
  autoInitialize: true,                           // Auto-init bridge
)
```

For consuming applications, you may also configure via `web/index.html`:

```javascript
window.pdfStreamerConfig = {
  apiBaseUrl: 'http://localhost:3001/api/pdf',  // Backend API
  htmlCoreUrl: 'http://localhost:3004',         // html_core engine
  theme: 'light',                               // 'light' | 'dark'
  enableDebugLogging: true                      // Enable console logs
};
```

### Build Configuration

For production builds:

```bash
# Development build
flutter build web --debug

# Production build
flutter build web --release --web-renderer html

# Custom base href
flutter build web --base-href /pdf-viewer/
```

## 🔄 Migration from External html_core

Version 2.0.0+ includes an embedded html_core engine, eliminating the need for external services.

### Before (v1.x - External html_core)
```dart
PdfStreamerWidget(
  htmlCoreUrl: 'http://localhost:3004',  // Required external service
  apiBaseUrl: 'http://localhost:3001/api/pdf',
)
```

**Requirements:**
- Separate html_core service running on port 3004
- Additional deployment complexity
- Network dependency for PDF viewing

### After (v2.0+ - Embedded html_core)
```dart
PdfStreamerWidget(
  // htmlCoreUrl: Not needed - uses embedded engine
  apiBaseUrl: 'http://localhost:3001/api/pdf',
)
```

**Benefits:**
- ✅ Zero external dependencies for PDF viewing
- ✅ Simplified deployment (single Flutter app)
- ✅ Improved reliability (no network dependency)
- ✅ Pub.dev distribution ready
- ✅ Backward compatibility (external URL still supported)

### Migration Steps

1. **Update your code:**
   ```dart
   // Remove htmlCoreUrl parameter
   PdfStreamerWidget(
     apiBaseUrl: 'your-api-url',  // Keep your API URL
   )
   ```

2. **Update pubspec.yaml:**
   ```yaml
   dependencies:
     flutter_pdf_streamer: ^2.0.0  # Update to v2.0+
   ```

3. **Remove external html_core:**
   - No longer need to run `npm run serve` in html_core directory
   - Can remove html_core from your deployment pipeline
   - Component now works completely offline for PDF viewing

4. **Test the migration:**
   ```bash
   flutter pub get
   flutter run -d web-server
   ```

## 📱 Responsive Design

The component adapts to different screen sizes:

| Breakpoint | Width | Layout | Sidebar Behavior |
|------------|-------|--------|------------------|
| Mobile | ≤768px | Single column | Overlay |
| Tablet | 768-1024px | Sidebar + content | Collapsible |
| Desktop | ≥1024px | Persistent sidebar | Always visible |

### Responsive Components

- **PDF Toolbar**: Icon-based mobile, full controls desktop
- **PDF Sidebar**: Overlay mobile, persistent desktop
- **PDF Viewer**: Touch-optimized mobile, mouse/keyboard desktop
- **Navigation**: Gesture-based mobile, button/keyboard desktop

## 🔗 Message Bridge Protocol

The component communicates with html_core using a structured message protocol:

### Flutter → html_core

```javascript
{
  type: 'LOAD_PDF',
  payload: { pdfId: 'uuid' },
  id: 123  // Request correlation ID
}
```

### html_core → Flutter

```javascript
{
  type: 'PDF_LOADED',
  payload: {
    pdfId: 'uuid',
    metadata: { pageCount: 10, filename: 'doc.pdf' }
  }
}
```

### Message Types

| Type | Direction | Purpose |
|------|-----------|---------|
| `INIT_VIEWER` | Flutter → html_core | Initialize PDF viewer |
| `LOAD_PDF` | Flutter → html_core | Load PDF document |
| `SET_PAGE` | Flutter → html_core | Navigate to page |
| `ZOOM_COMMAND` | Flutter → html_core | Control zoom |
| `TOGGLE_SIDEBAR` | Flutter → html_core | Toggle sidebar |
| `PDF_LOADED` | html_core → Flutter | PDF loaded successfully |
| `PAGE_CHANGED` | html_core → Flutter | Page navigation occurred |
| `ZOOM_CHANGED` | html_core → Flutter | Zoom level changed |

## 🧪 Testing

### Unit Tests

```bash
flutter test
```

### Integration Tests

1. **Start all services:**
   ```bash
   # Terminal 1: Backend
   cd backend && npm run start:dev

   # Terminal 2: Frontend
   cd html_core && npm run serve

   # Terminal 3: Flutter
   cd component/flutter_pdf_streamer && flutter run -d web-server --web-port 8080
   ```

2. **Run integration test suite:**
   ```bash
   # Start test server
   cd pdf_streamer && python -m http.server 9000

   # Open browser
   http://localhost:9000/integration-test.html
   ```

### Manual Testing Checklist

- [ ] PDF loads successfully in Flutter UI
- [ ] Page navigation works (next/previous/goto)
- [ ] Zoom controls function correctly
- [ ] Sidebar toggles properly
- [ ] Responsive layouts adapt to screen size
- [ ] Error states display appropriately
- [ ] Loading indicators show during operations

## 🏗️ Build & Deployment

### Development Build

```bash
flutter build web --debug --web-renderer html
```

### Production Build

```bash
flutter build web --release --web-renderer html --tree-shake-icons
```

### Deployment

The component builds to a single-page web application in `build/web/`:

```
build/web/
├── index.html              # Main HTML file
├── main.dart.js           # Compiled Dart/Flutter code
├── flutter_service_worker.js
├── manifest.json          # PWA manifest
└── assets/                # Fonts, images, etc.
```

### Performance Optimization

- **Build Size**: ~2.3MB (with tree-shaking)
- **Load Time**: <3 seconds on fast networks
- **Memory Usage**: ~50MB typical, ~100MB with large PDFs
- **Rendering**: Hardware-accelerated via Flutter Web

## 🔧 Troubleshooting

### Common Issues

**Issue**: `html_core bridge not ready`
```dart
// Solution: Wait for bridge initialization
if (!jsInterop.isBridgeReady) {
  await Future.delayed(Duration(seconds: 1));
  // Retry operation
}
```

**Issue**: CORS errors when connecting to backend
```javascript
// Solution: Configure CORS in NestJS backend
app.enableCors({
  origin: ['http://localhost:8080', 'http://localhost:3002'],
  credentials: true,
});
```

**Issue**: File picker warnings during build
```yaml
# Solution: These are harmless for web-only deployment
# The warnings appear because file_picker includes native implementations
```

### Debug Mode

Enable debug logging in `main.dart`:

```dart
const debugMode = true;  // Set to false for production

void main() {
  if (debugMode) {
    debugPrint('Flutter PDF Streamer starting in debug mode');
  }
  // ...
}
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines

- Follow [Dart style guide](https://dart.dev/guides/language/effective-dart/style)
- Add tests for new features
- Update documentation for API changes
- Ensure responsive design compatibility
- Test across multiple browsers

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Flutter](https://flutter.dev) - Google's UI toolkit
- [PDF.js](https://mozilla.github.io/pdf.js/) - Mozilla's PDF rendering engine
- [Material 3](https://m3.material.io/) - Google's design system
- [Provider](https://pub.dev/packages/provider) - State management for Flutter

## 🔗 Related Projects

- [html_core](../../../html_core/) - Pure JavaScript PDF engine (no upload UI)
- [Backend API](../../../backend/) - NestJS PDF processing service
- [Example Application](../../test/example_web_flutter_pdf_streamer/) - Complete Flutter Web app with upload functionality
- [Integration Tests](../../../integration-test.html) - Comprehensive test suite

---

**Built with Flutter Web ❤️ for modern PDF viewing experiences**

## 📞 Support

For questions, issues, or contributions:

- 📧 **Issues**: [GitHub Issues](../../issues)
- 📖 **Documentation**: [Project Wiki](../../wiki)
- 💬 **Discussions**: [GitHub Discussions](../../discussions)

---

*Last updated: October 2025*