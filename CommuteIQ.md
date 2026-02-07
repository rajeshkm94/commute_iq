You are GitHub Copilot acting as a Senior Flutter Engineer.

This Markdown file is the single source of truth for the Flutter application.

Instructions:
1. Read and follow every section of this Markdown file carefully.
2. Treat all requirements, flows, and features as mandatory unless explicitly marked optional.
3. Build the Flutter app using the latest stable Flutter version with null safety.
4. Use clean architecture:
   - presentation/
   - domain/
   - data/
5. Choose one state management approach (Bloc / Riverpod / Provider) and use it consistently.
6. Implement all screens, navigation, models, services, and business logic described here.
7. Create reusable widgets and follow Material Design guidelines.
8. Handle loading, empty, and error states.
9. Ensure responsive layouts for mobile devices.
10. Do not invent features or skip requirements.
11. If something is ambiguous, make a reasonable assumption and document it in comments.
12. Ensure the project builds and runs without errors.

Output expectations:
- Generate complete Dart files.
- Maintain a clean and scalable folder structure.
- Write production-ready code only.

Start implementing the Flutter application strictly based on the content of this Markdown file.


# 🚀 Enterprise AI Prompt  
## Flutter App – AI Commute Cost Analyzer & Predictor (Play Store Ready)

---

## 🎯 Product Vision

Build a **production-grade Flutter mobile application** that analyzes **daily commute routes and transport modes**, calculates **actual travel costs**, and uses **AI-based prediction** to recommend the **cheapest and best commute option**.

The app must be:
- Play Store compliant
- Free + Paid (Pro) ready
- Offline-first for calculations
- Scalable and enterprise-structured

---

## 🧠 Core AI Use Case

The AI must:
- Analyze **2-way route distances**
- Analyze **transport modes**
- Calculate:
  - Cost per km
  - Daily commute cost
  - Monthly cost
  - Yearly projection
- Rank options by **cheapest**
- Explain reasoning clearly
- Avoid hallucinated numbers

Example Output:
> “Bike via Route A saves ₹420/month compared to Bus.”

---

## 📱 Tech Stack & Architecture

### Technology
- Flutter (latest stable)
- Dart
- Clean Architecture
  - Presentation
  - Domain
  - Data
- State Management: Riverpod or Bloc
- Dependency Injection: get_it
- Local Storage: Hive / SharedPreferences
- AI Integration: REST-based LLM API
- Auth: Firebase Auth (Google - Optional)
- Charts: Lightweight Flutter chart library
- Localization: flutter_localizations, intl, easy_localization/slang


---

## 🎨 UI & UX Design Specifications

### 1️⃣ Design Philosophy
- **Apple Human Interface Guidelines (HIG)** principles:
  - **Deference**: The UI should recede, letting content (costs & savings) take center stage.
  - **Clarity**: Text must be legible at every size, icons precise and lucid, adornments subtle and appropriate.
  - **Depth**: Use layers and motion to convey hierarchy and position.
- **Visual Style**: Clean, modern, "Neo-Brutalism" or "Glassmorphism" touches where appropriate, but prioritizing standard native feel for trust.

### 2️⃣ Color System (WCAG AA+ Compliant)
- **Primary Brand**: `Midnight Blue` (#00509D) - Trust, Finance, Professional.
    - *Dark Mode*: `Electric Blue` (#4CC9F0).
- **Secondary**: `Success Green` (#06D6A0) - For savings and positive recommendations.
- **Alert/Error**: `Crimson Red` (#D00000) - For cost overruns or errors.
- **Backgrounds**:
    - Light: `#FFFFFF` (Surface), `#F8F9FA` (Background).
    - Dark: `#121212` (Background), `#1E1E1E` (Surface).
- **Text**:
    - Primary: `#212529` (Light Mode), `#E9ECEF` (Dark Mode).
    - Secondary: `#6C757D` (Light Mode), `#ADB5BD` (Dark Mode).
- **Contrast**: All text/background combinations must maintain at least a **4.5:1** contrast ratio.

### 3️⃣ Typography
- **Font Family**: System Default (San Francisco on iOS, Roboto/Inter on Android) for native feel and performance.
- **Scale**:
  - **H1 (Headlines)**: 28sp/pt, Bold.
  - **H2 (Section Headers)**: 22sp/pt, Semi-Bold.
  - **H3 (Card Titles)**: 18sp/pt, Medium.
  - **Body**: 16sp/pt, Regular.
  - **Caption/Label**: 12sp/pt, Medium/Regular.

### 4️⃣ Component Standards
- **Buttons**:
  - Height: Minimum **48px** (touch target).
  - Corner Radius: **12px** or Pill-shaped.
  - States: Distinct Normal, Pressed (0.8 opacity), and Disabled (grayscale).
- **Cards**:
  - Background: Surface color with subtle shadow (`box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1)`).
  - Corner Radius: **16px**.
  - Padding: **16px** standard.

### 5️⃣ Accessibility (a11y)
- **Dynamic Type**: UI must scale with system font size settings.
- **Screen Readers**: All interactive elements must have semantic labels (e.g., "Calculate Commute Cost" instead of just "Button").
- **Touch Targets**: Minimum **44x44pt** for all clickable elements.
- **Dark Mode**: Fully supported system-wide.

### 6️⃣ Splash Screen (AI Theme)
- **Visual**: Lottie Animation of a digital brain, neural nodes connecting, or a futuristic map route forming.
- **Animation**: Smooth fade-in, 2-3 second loop, seamless transition to "Smart Onboarding".
- **Text Effect**: "Initializing CommuteIQ..." typewriter effect.
- **Tech**: Use `lottie_flutter` package.

---

### 6️⃣ 🌍 Internationalization & Localization
- **Core Strategy**: Dynamic runtime language switching without restart.
- **Supported Languages (50+)**:
  - **Americas**: English (US/UK), Spanish (LATAM/Spain), Portuguese (Brazil/Portugal), French (Canada).
  - **Europe**: German, Italian, Russian, Dutch, Polish, Ukrainian, Swedish, Norwegian, Danish, Finnish, Greek, Czech, Romanian, Hungarian, Serbian, Croatian, Bulgarian, Slovak.
  - **Asia**: Chinese (Simplified/Traditional), Japanese, Korean, Vietnamese, Thai, Indonesian, Malay, Filipino, Lao, Khmer, Burmese.
  - **India (Indic)**: Hindi, Bengali, Tamil, Telugu, Marathi, Gujarati, Kannada, Malayalam, Punjabi, Urdu, Assamese, Odia.
  - **Middle East & Africa**: Arabic, Hebrew, Turkish, Persian, Swahili, Amharic.
  - **RTL Support**: Arabic, Hebrew, Persian, Urdu (UI must automatically mirror layouts).
- **Localization Scope**:
  - **UI Strings**: All static text extracted to ARB/JSON files.
  - **Currency**: Auto-formatting based on locale (e.g., ₹1,200 vs $1,200).
  - **Dates**: Localized date patterns (DD/MM/YYYY vs MM/DD/YYYY).
  - **AI Responses**: System prompt injected with "Reply in [User Language]" instruction.

---

## 🧩 Core Features

### 1️⃣ Commute Input
- **Routes (Dynamic & Google Maps Integrated)**
  - **Dynamic Route Creation**:
    - User can add unlimited routes (e.g., "Highway", "Scenic", "Short-cut").
    - **Google Maps Integration**:
      - **Interactive Map**: User searches locations or drops pins for Start/End points.
      - **Auto-Distance**: App calculates precise 2-way driving distance using Google Routes API.
      - **Visual Feedback**: Show route path on a mini-map within the route card.
  - **Manual Override**: Option to manually input distance if API limits are reached or for offline use.
- **Transport Registry (Dynamic Hierarchy)**
  - **Level 1: Transport Mode (Category)**
    - *Definition*: Broad category (e.g., Car, Bike, Metro).
    - *Dynamic*: User can add new Categories (Name + Icon).
  - **Level 2: Vehicle / Variant (Specific Entity)**
    - *Definition*: Specific instance under a Mode (e.g., "My Honda City", "Office Bus", "Morning Walk").
    - *Properties*:
      - **Fuel Type**: Petrol, Diesel, CNG, Electric, Hybrid.
      - Efficiency:
        - Liquid Fuel: km/l
        - CNG: km/kg
        - EV: kWh/km
      - **EV Specifics**: Battery Capacity (kWh), Range (km), Charging Rate (kW).
      - Cost Factor (Fuel Price per L/kg, Ticket Price, **Home/Public Charging Rate / kWh**).
      - Fixed Daily Cost (Parking, Tolls).
- Working days/month

Requirements:
- Validation
- Editable
- Persist locally

---

### 2️⃣ Cost Calculation Engine (Local)
- **Formulas**:
  - `DailyCost (Fuel) = (Distance * 2 * CostPerKm) + Tolls + Parking`
  - `DailyCost (EV) = (Distance * 2 * (EnergyConsumption_kWh_per_km * Cost_per_kWh)) + Tolls + Parking`
  - `MonthlyCost = DailyCost * WorkDaysPerMonth`
  - `YearlyCost = MonthlyCost * 12`
  - `Savings = Cost(Driving) - Cost(Alternative)`
- **Constraint**: All calculations happening strictly on-device (Dart).
- **Edge-Case Handling**: Handle `WorkDays = 0`, `CostPerKm = 0`, and missing return trips.

---

### 3️⃣ AI Recommendation Engine
- **Input Schema (Sent to AI)**:
  ```json
  {
    "routes": [{"id": "A", "dist": 15, "traffic": "high"}],
    "modes": [{"id": "car", "cost_per_km": 12}, {"id": "metro", "daily_fare": 40}],
    "user_pref": "lowest_cost"
  }
  ```
- **Analysis Logic**: Compare Time vs Money trade-offs.
- **Output**: Ranked list 1-3.
- **Confidence**: Based on data completeness (e.g., if traffic data missing -> 0.7).

---

## 🤖 Internal AI System Prompt

```text
Role: Commute Optimizer
Task: Analyze user commute data and recommend the best transport mode.
Strict Rules:
1. prioritization: LOWEST COST is #1 priority unless Time Difference > 60 mins.
2. Tone: Professional, encouraging, financial-advisor style.
3. Output: JSON only. No markdown.
4. Validation: If custom mode "Helicopter" is added, flag as "High Carbon".
```


---

## 🆓 Free Version
- **Core**: Unlimited Cost Calculations (Local).
- **AI Limit**: 3 AI Insights / Day.
- **History**: Rolling 7-day log.
- **Ads**: Banner (Bottom) + Interstitial (After 3rd calculation).
- **Offline**: Full read-only access.

---

## 💎 Pro Version
- **AI**: Unlimited Advanced Predictions.
- **History**: Lifetime storage & trends.
- **Exports**: PDF Reports, CSV Data dump.
- **Experience**: Ad-free, Custom App Icons.
- **Cloud**: Firebase Sync for multi-device access.
- **Alerts**: "Leave by 8:15 AM to save 10 min" (Traffic integration).

---

## � Reports & Analytics

### 1️⃣ User Reporting (Pro Feature)
- **PDF Export**:
  - *Header*: App Logo + User Name + Date Range.
  - *Body*: Pie chart (Cost breakdown), Bar chart (Monthly trends).
  - *Footer*: "Generated by CommuteIQ".
- **CSV Export**: `Date, Mode, Distance, Cost, Duration, Weather`.
- **Periodic**: End-of-month push notification with summary.

### 2️⃣ System Logging (Dev Tools & Analytics)
- **Crash Reporting**: `Firebase Crashlytics` (Fatal exceptions).
- **Performance**: `Firebase Performance` (App start < 2s).
- **Analytics Event Schema**:
  - `logEvent('calculate_cost', {'mode': 'car', 'dist': 12.5})`
  - `logEvent('view_pro_page', {'source': 'settings_banner'})`
  - `logEvent('error_boundary', {'code': 'E404', 'msg': 'Route not found'})`
- **Privacy**: **Strictly NO** route coordinates or user names in cloud logs.

---

## 🛡️ Safety & SOS

### 1️⃣ Emergency Contact Management
- **Contacts**: Allow user to add up to 3 trusted contacts (Name + Phone).
- **Storage**: Contacts stored securely on-device.

### 2️⃣ SOS Actions
- **Trigger**: One-tap floating action button (FAB) or Shake-to-SOS (configurable).
- **Action**:
  - Auto-dial primary emergency contact.
  - Send SMS to all contacts with message: "Emergency! I need help. Last location: [Maps Link]".

### 3️⃣ Crash Detection (Beta)
- **Sensor Logic**: Monitor accelerometer/gyroscope for sudden high-G stops.
- **Workflow**: Impact detected -> 30s Countdown Alarm -> If not cancelled -> Trigger SOS Action.
- **Permissions**: Requires explicit `SMS`, `Phone`, and `Location` permissions.

---

## ⚡ Robustness & Smart Features (Foolproof Design)

### 1️⃣ Smart Onboarding (Input Guardian)
- **Interactive Wizard**: Step-by-step guide (e.g., "How do you commute?" -> "Distance?").
- **Auto-Suggestions**: Pre-fill avg fuel costs and mileage based on user region to prevent bad data.

### 2️⃣ Data Integrity & Backup
- **Local Backup**: "Export to File" for Free users (JSON) to prevent data loss.
- **Validation**: Strict input rules (e.g., Cost > 0, Distance < 200km check).
- **Error Handling Strategy**:
  - **User-Friendly Codes**:
    - `E-OFF`: "You are offline. Showing cached rates."
    - `E-API`: "Weather service unavailable. Using average stats."
    - `E-GPS`: "Location access needed for automatic distance."

### 3️⃣ Weather Integration (Contextual)
- **Feature**: Pull daily weather summary.
- **Logic**: If Rain/Snow detected -> Downgrade "Bike/Walk" recommendation score dynamically.

### 4️⃣ Smart Reminders
- **Geo-Fencing**: "You arrived at work. Log commute?" notification.
- **Maintenance**: "You biked 500km. Service time?" alert.

### 5️⃣ Gamification (Eco-Meter)
- **Streaks**: "5 days of savings!" badge.
- **Impact**: "You saved 10kg CO2 vs driving a car" visual tracker.

---

## 🚀 Next-Level Features (Growth & Utility)

### 1️⃣ Health & Wellness Integration (Sync)
- **Feature**: Sync with **Google Fit / Apple Health**.
- **Metrics**: "Calories Burned" & "Active Minutes" vs Driving.

### 2️⃣ Voice Commands & Shortcuts
- **Feature**: Siri Shortcuts & Google Assistant support.
- **Usage**: "Hey Google, log my commute" (Hands-free safety).

### 3️⃣ Tax Deduction Mode (Pro)
- **Feature**: Generate IRS/HMRC compliant mileage logs.
- **Export**: Specialized PDF/CSV format for tax filing.

### 4️⃣ Carpool/Ride-Share ROI
- **Feature**: "Split the Cost" calculator.
- **Logic**: Compare driving alone vs. sharing fuel costs with 2-3 people.

### 5️⃣ Corporate/Team Challenges (B2B)
- **Feature**: "Office Leaderboard".
- **Metric**: Total CO2 saved by the company/team.

---

## �💡 REQUIRED OUTPUTS FROM AI

### 1️⃣ Play Store Listing (JSON)
```json
{
  "title": "CommuteIQ - AI Commute Cost Saver",
  "short_description": "Compare daily commute costs. Save money & carbon with AI.",
  "full_description": "CommuteIQ helps you find the cheapest and fastest way to work...\n\nFeatures:\n- Compare Car vs Metro vs Bike\n- Real-time Fuel Cost Calculator\n- AI Commute Predictions",
  "graphics": {
    "feature_graphic": "1024x500.png",
    "icon": "512x512.png"
  }
}
```

---

### 2️⃣ Flutter Folder Structure (Feature-First)

```text
lib/
├── core/
│   ├── constants/ (app_colors.dart, api_endpoints.dart)
│   ├── utils/ (date_formatter.dart, currency_helper.dart)
│   ├── errors/ (failures.dart, exceptions.dart)
│   └── services/ (local_storage.dart, api_client.dart)
├── features/
│   ├── commute_input/
│   │   ├── presentation/ (pages, widgets, providers)
│   │   ├── domain/ (entities, repositories)
│   │   └── data/ (models, datasources)
│   ├── analysis/
│   │   ├── logic/ (cost_calculator.dart)
│   │   └── ai/ (prompt_builder.dart)
│   └── dashboard/
├── shared/
│   ├── widgets/ (primary_button.dart, custom_textfield.dart)
│   └── themes/ (light_theme.dart, dark_theme.dart)
└── main.dart
```


---

### 3️⃣ AI Mock Responses (Matches Input Schema)
```json
{
  "ranked_options": [
    {
      "rank": 1,
      "mode": "Metro",
      "cost_monthly": 1200,
      "time_daily_min": 45,
      "reason": "Cheapest option. Saves ₹3000 vs Car."
    },
    {
      "rank": 2,
      "mode": "Car (Rideshare)",
      "cost_monthly": 3500,
      "time_daily_min": 30,
      "reason": "Fastest. Costs 3x more than Metro."
    }
  ],
  "confidence_score": 0.95,
  "recommendation": "Switch to Metro for 3 days/week."
}
```

### 4️⃣ Monetization + Ads Configuration
- **AdMob IDs (Test)**:
  - Banner: `ca-app-pub-3940256099942544/6300978111`
  - Interstitial: `ca-app-pub-3940256099942544/1033173712`
- **In-App Products (Store IDs)**:
  - `com.commuteiq.pro.monthly`
  - `com.commuteiq.pro.yearly`
- **Pricing Strategy (Suggestions)**:
  - **Free**: ₹0 (Ads + Basic Features).
  - **Pro Monthly**: ₹99 / $1.49.
  - **Pro Yearly**: ₹899 / $12.99 (Best Value).
- **Gating Logic**:
  - `if (!user.isPro && calculationCount > 3) showInterstitial()`

---

### 5️⃣ Terms & Conditions Draft (Key Clauses)
1.  **Usage Rights**: Personal, non-commercial use only.
2.  **Disclaimer**: "Results are estimates based on user input. Actual costs may vary."
3.  **AI Limitation**: "AI recommendations are advisory. CommuteIQ is not liable for travel delays or incidents."
4.  **Subscriptions**: "Auto-renewable. Cancel 24h before renewal to avoid charges."
5.  **Refunds**: "Handled directly via Apple/Google Store policies."

---

### 6️⃣ Privacy Policy (GDPR/CCPA)
1.  **Data Collection**: "We collect NO names, emails, or phone numbers in the Free version."
2.  **Location Data**: "GPS is used ONLY locally for distance calculation. We do not track or store history."
3.  **Third-Party**: "AdMob may collect device identifiers for ad personalization."
4.  **User Rights**: "Delete App = Delete All Data."

---

### 🧪 Unit Testing Requirements
-   **Unit Tests (`test/unit`)**:
    -   `CostCalculator`: Verify math for `distance=0`, `cost=0`, `days=30`.
    -   `InputValidator`: Ensure `fuel_price` cannot be negative.
-   **Widget Tests (`test/widget`)**:
    -   `PumpWidget`: Tap "Calculate" -> Verify Loading Spinner appears.
    -   `PumpWidget`: Verify "Premium" badge displays if `isPro=true`.
-   **Integration Tests**:
    -   Full flow: Enter Data -> Calculate -> View Result -> Save.

---

### 🤖 Offline ML Model (Future Scope)
- **Tech**: `tflite_flutter` (TensorFlow Lite).
- **Model Type**: Linear Regression (Relationship between Distance/Mode & Cost).
- **Features**: `Distance`, `Mode_ID`, `Fuel_Price_Trend`, `Traffic_Index` (from historical data).
- **Inference**: High-speed, on-device prediction for "Future Cost" graph.

---

### 🔐 Security & Compliance
- **API Keys**: Store in `local.properties` (git-ignored). Accessed via `flutter_dotenv`.
- **Obfuscation**: Build releases with `--obfuscate --split-debug-info`.
- **Local Data**: `FlutterSecureStorage` for Auth Tokens. `Hive` (encrypted box) for User History.
- **GDPR**: "Export Data" and "Delete Account" buttons must be functional.

---

### 📦 Final Deliverables
- **Source Code**: Full Flutter Project (Clean Arch, Riverpod).
- **Screens**:
  1.  **Splash**: Animated Lottie.
  2.  **Onboarding**: 3-step Wizard.
  3.  **Home/Dashboard**: Cards, Charts, "Log Commute" FAB.
  4.  **Calculator**: Form with Dynamic Inputs.
  5.  **Results**: Cost breakdown + AI Insight Card.
  6.  **Settings**: Pro upgrade, Theme, Language.
- **Tests**: Minimum 80% coverage (Unit + Widget).
- **Assets**: App Icon (512px), Feature Graphic (1024px).

---

### 🧠 Critical Business Rule
- **Primary Goal**: Always recommend the **LOWEST COST** option.
- **Secondary Goal**: Highlight "Fastest" option if time saving > 30 mins.
- **Conflict Logic**: If `Cost(Bus) < Cost(Car)` but `Time(Bus) > 2hrs`, recommend "Car (Rideshare)" as Balanced Option.

---

### 🔥 Confirmed App Name
- **CommuteIQ** (Official)

---

### ✅ Next Steps: Execution Phase
1.  **Initialize Project**: `flutter create commute_iq`
2.  **Setup Architecture**: Copy this prompt into Cursor/Copilot to generate the scaffold `lib/` structure.
3.  **Install Dependencies**: Add `flutter_riverpod`, `go_router`, `hive`, `lottie`.
4.  **Launch**: Develop -> Test -> Deploy to Play Store.

**You are now ready to build a production-grade, monetizable Flutter product! 🚀**