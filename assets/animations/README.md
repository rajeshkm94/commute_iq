# Animation Assets

This folder contains Lottie animation files for CommuteIQ.

## Required Animations

### 1. **splash_animation.json**
- **Purpose**: Splash screen animation
- **Theme**: Digital brain, neural network connections, or futuristic map route forming
- **Duration**: 2-3 seconds loop
- **Style**: Modern, tech-focused, smooth

### 2. **loading_spinner.json** (Optional)
- **Purpose**: Loading indicator
- **Theme**: Circular progress with commute icons
- **Duration**: 1-2 seconds loop

### 3. **success_checkmark.json** (Optional)
- **Purpose**: Success confirmation animations
- **Theme**: Animated checkmark or tick
- **Duration**: 1 second

## How to Add Animations

1. Download Lottie animations from:
   - [LottieFiles](https://lottiefiles.com/)
   - [Lordicon](https://lordicon.com/)
   - Create custom animations in Adobe After Effects with Bodymovin plugin

2. Save JSON files to this directory

3. Update `assets` in `pubspec.yaml` if needed (already configured)

4. Use in code:
```dart
import 'package:lottie/lottie.dart';

Lottie.asset('assets/animations/splash_animation.json')
```

## Current Status

🟡 **Placeholder files needed** - Add actual Lottie JSON animations to this folder.

The app currently uses `flutter_animate` as a fallback on the splash screen.

## Recommended Search Terms

When searching for animations on LottieFiles:
- "neural network"
- "brain ai"
- "route path animation"
- "tech loading"
- "digital map"
- "commute travel"
