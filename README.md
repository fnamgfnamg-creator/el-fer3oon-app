# EL FER3OON TRADING

A professional Flutter Android trading application with elegant dark design, animated backgrounds, and comprehensive user flow management.

## Features

### 🎨 Design & UI
- **Dark, elegant theme** with cyber/hacker aesthetic
- **Animated particle background** with data flow visualization
- **Smooth transitions** between all screens
- **Professional gradient effects** and glowing elements
- **Responsive layouts** optimized for mobile devices

### 📱 Application Flow

1. **Splash Screen**
   - Animated loading with app branding
   - Auto-navigation based on user status
   - 3-second elegant introduction

2. **Welcome Screen**
   - Primary "START" button
   - Support button with Telegram integration
   - Professional introduction to the app

3. **Registration Gate**
   - Clear registration requirements
   - Direct link to Quotex partner registration
   - "Already Registered" option for existing users

4. **UID Input Screen**
   - Clean input interface for Quotex UID
   - Automatic device ID generation (UUID)
   - Input validation
   - Sets status to PENDING upon submission

5. **Pending Verification Screen**
   - Animated verification indicator
   - Display of UID and Device ID
   - Copy-to-clipboard functionality
   - Contact support with pre-filled message
   - Auto-refresh to check activation status

6. **Main Trading Screen**
   - Integrated WebView for Quotex platform
   - Signal button with 1-minute timer
   - Synced with device clock
   - Account information dialog
   - Logout functionality
   - Only accessible when account is ACTIVE

### 🔧 Technical Features

- **Local Storage**: SharedPreferences for persistent data
- **UUID Generation**: Unique device identification
- **State Management**: Provider pattern
- **WebView Integration**: Full Quotex platform access
- **URL Launcher**: External links (Telegram, Quotex)
- **Timer System**: Signal synchronization with 1-minute candles
- **Modular Architecture**: Clean, maintainable code structure

### 📊 Data Management

The app stores:
- **Device ID**: Auto-generated UUID (permanent)
- **User UID**: Quotex account identifier
- **Account Status**: PENDING or ACTIVE
- **PassKey**: Verification key (set by admin)
- **Welcome Flag**: First-time user tracking

### 🚀 Signal System

- One signal per minute maximum
- Synced with device clock
- Aligned with 1-minute candle start
- Visual timer countdown
- Disabled during cooldown period
- Ready for backend integration

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── screens/
│   ├── splash_screen.dart            # Animated splash
│   ├── welcome_screen.dart           # Welcome & intro
│   ├── registration_gate_screen.dart # Registration gate
│   ├── uid_input_screen.dart         # UID entry
│   ├── pending_screen.dart           # Verification wait
│   └── main_trading_screen.dart      # Trading interface
├── services/
│   ├── storage_service.dart          # Local data management
│   └── auth_service.dart             # Authentication state
└── widgets/
    └── animated_background.dart       # Particle animation
```

## Setup Instructions

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Android Studio or VS Code
- Android device/emulator (API 21+)

### Installation

1. **Clone or create the project**
```bash
flutter create el_fer3oon_trading
cd el_fer3oon_trading
```

2. **Replace pubspec.yaml** with the provided configuration

3. **Copy all Dart files** to their respective locations in the `lib/` folder

4. **Update AndroidManifest.xml** at `android/app/src/main/AndroidManifest.xml`

5. **Get dependencies**
```bash
flutter pub get
```

6. **Run the app**
```bash
flutter run
```

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.2
  animated_text_kit: ^4.2.2
  lottie: ^2.7.0
  shimmer: ^3.0.0
  shared_preferences: ^2.2.2
  uuid: ^4.2.2
  webview_flutter: ^4.4.2
  url_launcher: ^6.2.2
  provider: ^6.1.1
```

## Configuration

### URLs (Update as needed)
- **Telegram Support**: `http://t.me/EL_FER3OON`
- **Quotex Registration**: `https://broker-qx.pro/?lid=1635606`
- **Trading Platform**: `https://quotex.com/trade`

## Future Backend Integration

The app is designed for easy backend integration:

### Activation API
```dart
// Endpoint to check account status
GET /api/activation/check?uid={uid}&device_id={device_id}

// Response
{
  "status": "ACTIVE" | "PENDING" | "REJECTED",
  "passKey": "string" // Only if ACTIVE
}
```

### Signal API
```dart
// Endpoint to get trading signal
GET /api/signals/latest?uid={uid}&passkey={passkey}

// Response
{
  "signal": "CALL" | "PUT",
  "asset": "string",
  "expiry": "1m",
  "timestamp": "ISO8601"
}
```

## Building for Production

### Build APK
```bash
flutter build apk --release
```

### Build App Bundle (for Play Store)
```bash
flutter build appbundle --release
```

### Generated files location
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- AAB: `build/app/outputs/bundle/release/app-release.aab`

## Testing Flows

### Test Account Activation
1. Run app → Welcome → Registration Gate
2. Click "I Already Registered"
3. Enter test UID (e.g., "12345678")
4. App shows Pending screen
5. Manually activate in storage:
   ```dart
   // Using ADB
   adb shell
   run-as com.example.el_fer3oon_trading
   cd shared_prefs/FlutterSharedPreferences.xml
   // Edit: account_status = "ACTIVE", pass_key = "test123"
   ```
6. App auto-refreshes to Trading screen

### Test Signal Timer
1. Navigate to Trading screen
2. Observe timer countdown
3. Button becomes enabled at start of new minute
4. Click to send signal
5. Timer resets to 60 seconds

## Security Notes

- Device ID is permanent and survives app reinstall
- PassKey is required for Trading screen access
- All sensitive data stored locally (encrypted by Android)
- No hardcoded credentials in source

## Customization

### Colors
Edit in `lib/main.dart`:
```dart
primaryColor: const Color(0xFF00D9FF),      // Cyan
secondary: const Color(0xFF7B2CBF),         // Purple
background: const Color(0xFF0A0E27),        // Dark blue
surface: const Color(0xFF1A1F3A),           // Card background
```

### Animations
Adjust in `lib/widgets/animated_background.dart`:
```dart
particles = List.generate(40, ...);  // Number of particles
speedX/speedY = ...;                 // Particle speed
opacity = ...;                       // Particle visibility
```

## Troubleshooting

### WebView not loading
- Ensure `INTERNET` permission in AndroidManifest.xml
- Check `usesCleartextTraffic="true"` is set
- Verify device has internet connection

### Telegram not opening
- Install Telegram app on device
- Check `queries` section in AndroidManifest.xml
- Test with device browser first

### Timer desync
- Timer syncs with device clock
- Ensure device time is accurate
- Timer resets on app restart

## License

Proprietary - All rights reserved

## Support

For technical support or inquiries:
- Telegram: [@EL_FER3OON](http://t.me/EL_FER3OON)

---

**Version**: 1.0.0  
**Last Updated**: January 2026  
**Platform**: Android (Flutter)