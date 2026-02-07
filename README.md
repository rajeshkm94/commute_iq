# CommuteIQ

An AI-powered commute cost analyzer and predictor Flutter application. Calculate your daily commute costs, compare transport modes, and get personalized AI recommendations for the cheapest and best commute options.

## Features

### Core Features
- 🚗 **Multi-Transport Support**: Car, Motorcycle, Scooter, Bus, Train, Metro, Auto Rickshaw, Taxi, Bicycle, Walking
- 📊 **Cost Calculation Engine**: Daily, monthly, and yearly cost calculations with comprehensive formulas
- 🤖 **AI Recommendations**: Personalized suggestions based on your routes and vehicles
- 🌍 **50+ Languages**: Full localization support with RTL languages
- 🌙 **Dark Mode**: Beautiful light and dark themes

### Safety Features
- 🆘 **Emergency SOS**: Quick emergency contact notification
- 🚨 **Crash Detection**: Automatic accident detection using device sensors
- 📍 **Location Sharing**: Share your location with emergency contacts

### Health & Wellness
- 🚶 **Calorie Tracking**: Track calories burned during walking/cycling
- 🌿 **CO₂ Emissions**: Monitor your carbon footprint

### Monetization
- 💎 **Free Tier**: Limited AI requests, ad-supported
- 👑 **Pro Version**: Unlimited AI, no ads, cloud backup, priority support

## Getting Started

### Prerequisites
- Flutter SDK 3.2.0 or higher
- Dart SDK 3.2.0 or higher
- Android Studio / VS Code with Flutter extensions
- Firebase project setup (for analytics and crash reporting)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/commute_iq.git
cd commute_iq
```

2. Copy environment file:
```bash
cp .env.example .env
```

3. Fill in your API keys in `.env`:
```
OPENAI_API_KEY=your_openai_api_key
GOOGLE_MAPS_API_KEY=your_google_maps_api_key
```

4. Install dependencies:
```bash
flutter pub get
```

5. Run code generation:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

6. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── core/
│   ├── constants/          # App colors, constants, locales
│   ├── data/              # Hive adapters
│   ├── errors/            # Failures and exceptions
│   ├── router/            # GoRouter configuration
│   ├── services/          # DI, storage, API client
│   └── utils/             # Formatters, validators
├── features/
│   ├── analysis/          # Cost calculator, AI service
│   ├── commute_input/     # Routes and vehicles management
│   ├── dashboard/         # Main dashboard
│   ├── history/           # Commute history
│   ├── onboarding/        # Onboarding flow
│   ├── safety/            # Emergency contacts, SOS
│   ├── settings/          # Settings, Pro upgrade
│   └── splash/            # Splash screen
├── shared/
│   ├── themes/            # Light/dark themes
│   └── widgets/           # Reusable widgets
└── main.dart
```

## Cost Calculation Formulas

### Fuel-based Vehicles
```
Daily Cost = (Distance / Fuel Efficiency) × Fuel Price + Fixed Costs
Monthly Cost = Daily Cost × Work Days + Insurance + Maintenance
```

### Electric Vehicles
```
Daily Cost = (Distance / EV Efficiency) × Electricity Price + Fixed Costs
```

### Public Transport
```
Monthly Cost = (Fare per km × Distance × Work Days) OR Monthly Pass Cost
```

### Health Metrics
```
Calories (Walking) = Distance × 60 kcal/km
Calories (Cycling) = Distance × 40 kcal/km
CO₂ Emissions = Distance × Emission Factor (g/km)
```

## Technologies Used

- **State Management**: Riverpod
- **Navigation**: GoRouter
- **Local Storage**: Hive
- **Network**: Dio
- **DI**: GetIt
- **Charts**: FL Chart
- **Animations**: Flutter Animate, Lottie
- **Ads**: Google Mobile Ads
- **In-App Purchases**: In App Purchase

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Flutter team for the amazing framework
- OpenAI for AI capabilities
- All contributors and beta testers
