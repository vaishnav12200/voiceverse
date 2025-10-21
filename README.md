# VoiceVerse - Flutter Edition

 **A beautiful, feature-rich voice and speech application built with Flutter**

##  Features

 **Text-to-Speech**
- Convert text to natural sounding speech
- Adjustable speech rate, pitch, and volume
- Multiple voice options

 **Voice Recording**
- Speech-to-text conversion
- Beautiful animated microphone button with pulse effect
- Real-time transcription
- Confidence score display

 **History Management**
- Save all your recordings and speeches
- Replay TTS history with one tap
- Delete individual items or clear all
- Timestamp for each entry

 **Modern UI**
- Material Design 3
- Dark/Light theme toggle
- Smooth gradient backgrounds
- Animated splash screen
- Beautiful bottom navigation

 **Settings**
- Theme customization
- App information
- Privacy policy
- Help & support

##  How to Run

1. **Connect your Android device via USB**
   - Enable USB Debugging on your device
   - Connect to PC

2. **Verify device connection:**
   ```bash
   adb devices
   flutter devices
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

4. **Or build APK:**
   ```bash
   flutter build apk --release
   ```
   APK will be in: `build/app/outputs/flutter-apk/app-release.apk`

##  Permissions

The app requires:
- **RECORD_AUDIO**: For voice recording
- **INTERNET**: For TTS engine
- **BLUETOOTH**: For audio output options

##  Dependencies

- `flutter_tts`: Text-to-speech functionality
- `speech_to_text`: Voice recognition
- `shared_preferences`: Local storage
- `provider`: State management
- `permission_handler`: Runtime permissions
- `intl`: Date formatting

##  Project Structure

```
lib/
 main.dart
 models/
    history_item.dart
 providers/
    theme_provider.dart
    tts_provider.dart
    stt_provider.dart
    history_provider.dart
 screens/
     splash_screen.dart
     home_screen.dart
     tts_screen.dart
     voice_record_screen.dart
     history_screen.dart
     settings_screen.dart
```

##  Quick Start

```bash
# Install dependencies
flutter pub get

# Run on connected device
flutter run

# Build release APK
flutter build apk --release
```

##  Notes

- First launch may take longer to build
- Grant microphone permission when prompted
- All data is stored locally on device
- No internet required after first launch (except for TTS engine)

---

**Version:** 1.0.0  
**Built with:** Flutter 3.35.2 + Dart SDK
