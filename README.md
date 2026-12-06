<div align="center">

# EventMeet

**A modern SwiftUI social event discovery and meetup organizer app for iOS.**

[![Swift](https://img.shields.io/badge/Swift-5.0-FA7343?style=flat-square&logo=swift&logoColor=white)](https://swift.org)
[![Platform](https://img.shields.io/badge/Platform-iOS%2018.5%2B-007AFF?style=flat-square&logo=apple&logoColor=white)](https://developer.apple.com/ios/)
[![Framework](https://img.shields.io/badge/UI-SwiftUI%20%26%20Charts-5856D6?style=flat-square)](https://developer.apple.com/xcode/swiftui/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)

[Features](#-features) • [Tech Stack](#-tech-stack) • [Architecture](#-project-structure) • [Getting Started](#-getting-started) • [Privacy](#-privacy--mock-services) • [License](#-license)

</div>

---

## ✨ Features

### 🏠 Event Discovery (`HomeView`, `EventCardView`)
- **Live Search & Category Filters:** Filter events in real time by title, location, or category chips (`Music`, `Sports`, `Food`, `Books`, `Social`, `Education`, `Other`) with live item counts.
- **Popular Events Carousel:** Horizontally scrollable highlight cards sorted by attendee count.
- **Weather Widget (`WeatherWidget`):** Displays current temperature and conditions at the top of the feed.
- **Pull-to-Refresh & Shimmer Skeletons:** Smooth `refreshable` feed updates paired with a custom `ShimmerModifier` loading state.
- **Floating Glassmorphic Tab Bar (`ContentView`):** Custom translucent floating navigation bar with spring transitions and haptic feedback (`UIImpactFeedbackGenerator`).

### 🎉 Multi-Step Event Wizard (`CreateEventView`)
- **Quick-Start Templates:** Start from preset templates (`Sport`, `Music`, `Food & Drink`, `Coffee Meetup`, `Education/Workshop`) or build a custom event from scratch.
- **5-Step Guided Flow:**
  1. **Template Selection** — Auto-populates category and suggested start times.
  2. **Basic Info** — Event title (50-character limit), category grid, quick date shortcuts, and date/time pickers.
  3. **Location & Capacity** — Manual venue input, popular location chips, participant slider (`2–50+`), and quick capacity presets.
  4. **Details** — Cover photo picker trigger, 500-character description editor, approval & participant visibility toggles.
  5. **Live Card Preview** — Real-time `EventCardPreview` before publishing.

### 📍 Event Details (`EventDetailView`)
- **Stretchy Parallax Cover Header:** Geometry-driven header with gradient overlay and cached/async imagery.
- **One-Tap Join & Capacity Guard:** Join events directly via `EventStore.toggleJoin`, automatically disabling when full.
- **Attendee Stack & Maps Integration:** Overlapping attendee avatars, native `ShareLink`, and Apple Maps turn-by-turn directions (`maps.apple.com`).
- **Similar Events:** Horizontal recommendations filtered by the same category.

### 📊 My Events & Analytics (`MyEventsView`)
- **Segmented Scopes & Modes:** Switch between *Created* / *Joined* events and *List* / *Calendar* views (graphical `DatePicker`).
- **Swift Charts Breakdown:** Interactive `BarMark` chart visualizing event counts per category.
- **Quick Actions:** Swipe actions and context menus for editing, sharing, duplicating, or cancelling events.

### 👤 Profile, QR Sharing & Settings (`ProfileView`, `SettingsView`)
- **PhotosPicker Avatar:** Pick a custom profile image from the photo library.
- **Animated Metrics & Badges:** Animated counters for created events, joined events, and rating alongside achievement progress bars.
- **CoreImage QR Profile Card:** Generates a scannable `eventmeet://` QR code using `CIFilter.qrCodeGenerator()` and supports native `ShareLink`.

### 🔔 Notifications & Modular Services
- **Notification Center (`NotificationCenterView`, `NotificationService`):** `UNUserNotificationCenter` permission & category registration (`eventReminder`, `newParticipant`, `eventStatus`, `emergency`) with Combine publishers and unread badge counts.
- **In-Memory Image Cache (`AsyncCachedImage`):** `NSCache`-backed image loader to avoid redundant network requests.
- **Ready-to-Wire Service Layer:** Protocol-driven `AuthService` (and standalone `LoginView`), `RealtimeService`, and `WeatherManager` designed for straightforward integration with Firebase Auth, Firestore, and live weather APIs.

> **Note:** The current UI strings and sample dataset are in Turkish, and all backend/weather/auth integrations run as local mocks so the app launches immediately without API keys or external setup.

---

## 🛠 Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Language** | Swift 5.0 |
| **UI Framework** | SwiftUI (iOS 18.5+) |
| **Data Visualization** | Swift Charts (`BarMark`) |
| **Reactive State** | Combine (`ObservableObject`, `@Published`, `PassthroughSubject`, `CurrentValueSubject`) |
| **Media & QR** | `PhotosUI` (`PhotosPicker`), `CoreImage` (`CIFilter.qrCodeGenerator`) |
| **Location & Maps** | `CoreLocation` (`CLLocationManager`), `MapKit`, Apple Maps URL scheme |
| **Notifications** | `UserNotifications` (`UNUserNotificationCenter`) |
| **Caching** | `Foundation` (`NSCache`, `URLSession`) |

---

## 📂 Project Structure

```text
EventMeet/
├── EventMeet.xcodeproj/              # Xcode project & shared build configuration
├── EventMeet/
│   ├── EventMeetApp.swift            # App entry point & notification permission setup
│   ├── ContentView.swift             # Root view with custom FloatingTabBar
│   ├── Theme.swift                   # Brand palette (emPrimary, emSecondary), gradients & fonts
│   ├── EventModel.swift              # Event, EventCategory, EventStatus & sample data
│   ├── Models.swift                  # EventTemplate & CreateEventStep wizard models
│   ├── EventStore.swift              # ObservableObject state store (search, filter, join, refresh)
│   ├── HomeView.swift                # Discovery feed, weather, search, category chips & popular list
│   ├── EventCardView.swift           # Reusable event card component
│   ├── EventDetailView.swift         # Parallax detail screen, directions, sharing & similar events
│   ├── CreateEventView.swift         # 5-step event creation wizard & preview components
│   ├── MyEventsView.swift            # List/Calendar views & Swift Charts category breakdown
│   ├── ProfileView.swift             # User profile, PhotosPicker avatar, badges & QR code
│   ├── SettingsView.swift            # Notification & distance unit preferences
│   ├── WeatherWidget.swift           # Compact weather banner card
│   ├── EventMeet.entitlements        # App Sandbox & read-only user-selected file entitlements
│   ├── Assets.xcassets/              # AccentColor & AppIcon asset catalogs
│   ├── Services/
│   │   ├── AuthService.swift         # AuthServicing protocol & mock Combine implementation
│   │   ├── NotificationService.swift # Local UNUserNotificationCenter & Combine feed manager
│   │   ├── RealtimeService.swift     # Mock Combine publishers for live attendees/status/typing
│   │   └── WeatherManager.swift      # CLLocationManagerDelegate & mock weather provider
│   ├── Utils/
│   │   ├── AsyncCachedImage.swift    # NSCache-backed async image view
│   │   └── Shimmer.swift             # Animated shimmer skeleton ViewModifier
│   └── Views/
│       ├── NotificationCenterView.swift # In-app notification feed with mark-all-read
│       └── Authentication/
│           └── LoginView.swift       # Standalone email/password login view
├── .gitignore
├── LICENSE
└── README.md
```

---

## 🚀 Getting Started

### Requirements
- **macOS** with **Xcode 16.4** (or newer)
- **iOS 18.5+ Simulator** or physical iOS device (recommended runtime target due to UIKit components such as `UIImage`, `UITabBar`, `UIImpactFeedbackGenerator`, and `UIApplication`)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/Saityce/EventMeet.git
   cd EventMeet
   ```

2. **Open in Xcode**
   ```bash
   open EventMeet.xcodeproj
   ```

3. **Run on Simulator**
   - Select the `EventMeet` scheme and an iPhone simulator (e.g., iPhone 16 / iOS 18.5+).
   - Press `⌘R` to build and run.

### Running on a Physical Device & Configuration Notes
- **Code Signing:** `DEVELOPMENT_TEAM` has been intentionally omitted for open-source distribution. To run on a physical iOS device, open **EventMeet target → Signing & Capabilities** in Xcode and select your own Apple Developer Team (and adjust the Bundle Identifier if needed).
- **Entitlements (`EventMeet.entitlements`):** Configured with App Sandbox (`com.apple.security.app-sandbox`) and read-only user-selected file access (`com.apple.security.files.user-selected.read-only`).
- **Optional Integrations:**
  - `WeatherManager.swift`: Currently serves mock weather data (`28°C`, sunny). Add `NSLocationWhenInUseUsageDescription` to your Info settings and connect WeatherKit or a weather API to enable live location-based weather.
  - `AuthService.swift` & `RealtimeService.swift`: Implemented with Combine mock publishers and ready to swap with Firebase Auth / Firestore or your preferred backend.

---

## 🔒 Privacy & Mock Services

- **No Secrets or Credentials:** This repository contains no API keys, tokens, `.env` files, or backend secrets.
- **Placeholder Assets:** Sample event avatars and cover photos use public placeholder URLs (`i.pravatar.cc` and `picsum.photos`), and sample user/event names are fictional.
- **Local-Only Execution:** Authentication, notifications, and event updates operate entirely in memory on-device in the current prototype.

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m "Add amazing feature"`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📄 License

Distributed under the **MIT License**. See [LICENSE](LICENSE) for more information.
