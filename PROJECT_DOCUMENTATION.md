# FitTrack - Comprehensive Fitness Tracking System (Mini Project)

## 1. Project Overview

**Objective:** FitTrack is a comprehensive fitness tracking application built with Flutter that enables users to monitor their daily health activities, set fitness goals, track progress over time, and earn achievements. The app provides a professional-grade solution for personal health management with features including activity logging, data visualization, goal setting, and persistent data storage.

**Core Functionality:** The application serves as a complete fitness management system where users can log multiple health metrics (steps, water intake, exercise duration, calories, distance, heart rate, weight), visualize their progress through interactive charts, maintain a historical record of activities, unlock achievements based on milestones, and customize their profile with personalized fitness goals.

---

## 2. Features

### Primary Features:
- **Multi-screen Navigation:** Home Dashboard, Statistics & Analytics, Activity History, Achievements, User Profile
- **State Management:** Provider pattern for reactive UI updates and centralized data management
- **Activity Management:** Log and track 8 different fitness metrics with auto-calculations
- **Data Visualization:** Interactive line and bar charts with multiple time period views (Week, Month, 3 Months, Year)
- **Achievement System:** Unlock 5 different achievements based on fitness milestones
- **Persistent Storage:** Hive NoSQL database for local data persistence across app sessions
- **Profile Customization:** Personalized fitness goals, BMI calculation, activity level tracking
- **Auto-Calculations:** Intelligent formulas for calories (steps × 0.04 + exercise × 5) and distance (steps ÷ 1312 km)

### Secondary Features:
- **Pull-to-Refresh:** Instant data synchronization on home screen
- **Form Validation:** Input validation for all user entries
- **Material Design 3:** Modern UI with gradient themes and smooth animations
- **Responsive Design:** Adaptive layouts for different screen sizes
- **Error Handling:** Graceful error states and user-friendly messages
- **Data Analytics:** Weekly averages and trend analysis
- **Activity History:** Chronological timeline with detailed daily records
- **Progress Tracking:** Visual progress rings showing goal completion percentage

---

## 3. Architecture and Structure

### Recommended Folder Structure:
```
lib/
├── main.dart                          # App entry point with Hive initialization
├── models/
│   ├── fitness_data.dart              # Fitness activity data model with Hive adapter
│   ├── user_profile.dart              # User profile model with BMI calculations
│   └── achievement.dart               # Achievement model with unlock tracking
├── providers/
│   └── fitness_provider.dart          # Central state management with ChangeNotifier
├── screens/
│   ├── home_screen.dart               # Main dashboard with progress rings
│   ├── statistics_screen.dart         # Charts and analytics view
│   ├── history_screen.dart            # Activity timeline
│   ├── achievements_screen.dart       # Achievement showcase
│   └── profile_screen.dart            # User profile editor
├── widgets/
│   ├── stat_card.dart                 # Reusable metric display card
│   ├── progress_ring.dart             # Circular progress indicator
│   └── quick_action_button.dart       # Action button component
├── utils/
│   └── constants.dart                 # App-wide constants, colors, styles
└── smartgrades.dart                   # Legacy file (unused)
```

### State Management:
The application uses the **Provider** package for state management. The `FitnessProvider` class extends `ChangeNotifier` and handles all data operations including:
- Loading data from Hive boxes on app initialization
- Managing fitness activity records with CRUD operations
- Tracking user profile information
- Managing achievement unlock status
- Calculating statistics and weekly averages
- Notifying UI listeners on data changes

### Data Flow:
1. User interacts with UI (e.g., logs activity)
2. Screen widget calls provider method
3. Provider updates internal state and Hive database
4. Provider calls `notifyListeners()`
5. Consumer widgets rebuild with new data

---

## 4. Setup & Dependencies

### pubspec.yaml (Complete Dependencies):

```yaml
name: fitness_tracker
description: "A comprehensive fitness tracking application"
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.5.4 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  
  # State Management
  provider: ^6.1.1
  
  # Local Database
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  
  # Charts & Visualization
  fl_chart: ^0.68.0
  
  # UI Components
  google_fonts: ^6.1.0
  font_awesome_flutter: ^10.6.0
  
  # Utilities
  intl: ^0.19.0
  uuid: ^4.3.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  
  # Hive Code Generation
  hive_generator: ^2.0.1
  build_runner: ^2.4.7
```

### Setup Instructions:

1. **Create Flutter Project:**
   ```bash
   flutter create fitness_tracker
   cd fitness_tracker
   ```

2. **Update Dependencies:**
   - Replace `pubspec.yaml` with the configuration above
   - Run: `flutter pub get`

3. **Project Structure:**
   - Create folder structure as outlined in section 3
   - Add all model, provider, screen, widget, and utility files

4. **Generate Hive Adapters:**
   ```bash
   flutter packages pub run build_runner build
   ```

5. **Run Application:**
   ```bash
   flutter run
   ```
   - For Android: Ensure emulator is running or device connected
   - For iOS: Ensure simulator is running (macOS only)

6. **Clean Build (if needed):**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

---

## 5. Core Data Models

### 5.1 Fitness Data Model

**File:** `lib/models/fitness_data.dart`

**Purpose:** Represents a single day's fitness activity with all tracked metrics.

**Key Fields:**
- `id` (String): Unique identifier using UUID
- `date` (DateTime): Activity date
- `steps` (int): Step count
- `waterGlasses` (int): Water intake in glasses
- `exerciseMinutes` (int): Exercise duration in minutes
- `caloriesBurned` (double): Calories burned (auto-calculated)
- `distance` (double): Distance traveled in km (auto-calculated)
- `heartRate` (int): Heart rate in BPM
- `weight` (double): Body weight in kg
- `notes` (String?): Optional user notes

**Hive Integration:**
- TypeId: 0
- Uses HiveObject for CRUD operations
- Fields annotated with @HiveField(index)

**Example:**
```dart
final activity = FitnessData(
  id: '123e4567-e89b-12d3-a456-426614174000',
  date: DateTime.now(),
  steps: 10000,
  waterGlasses: 8,
  exerciseMinutes: 30,
  caloriesBurned: 550.0,  // Auto-calculated
  distance: 7.6,          // Auto-calculated
  heartRate: 72,
  weight: 70.5,
  notes: 'Morning run + evening walk',
);
```

### 5.2 User Profile Model

**File:** `lib/models/user_profile.dart`

**Purpose:** Stores user information and fitness goals.

**Key Fields:**
- `name` (String): User's name (default: "User")
- `age` (int): User's age
- `gender` (String): Gender selection
- `height` (double): Height in cm
- `targetWeight` (double): Weight goal in kg
- `stepGoal` (int): Daily step target (default: 10000)
- `waterGoal` (int): Daily water target (default: 8)
- `exerciseGoal` (int): Daily exercise target in minutes (default: 30)
- `calorieGoal` (double): Daily calorie target (default: 2000)
- `activityLevel` (String): Activity level (Sedentary/Light/Moderate/Active/Very Active)

**Methods:**
- `calculateBMI(double currentWeight)`: Returns BMI value
- `getBMICategory(double bmi)`: Returns category string (Underweight/Normal/Overweight/Obese)

**Example:**
```dart
final profile = UserProfile(
  name: 'John Doe',
  age: 25,
  gender: 'Male',
  height: 175.0,
  targetWeight: 70.0,
  stepGoal: 12000,
  waterGoal: 10,
  exerciseGoal: 45,
  calorieGoal: 2200,
  activityLevel: 'Active',
);

double bmi = profile.calculateBMI(72.5); // 23.67
String category = profile.getBMICategory(bmi); // "Normal"
```

### 5.3 Achievement Model

**File:** `lib/models/achievement.dart`

**Purpose:** Tracks user milestones and unlockable achievements.

**Key Fields:**
- `id` (String): Unique identifier
- `title` (String): Achievement name
- `description` (String): Achievement description
- `iconName` (String): Icon identifier
- `isUnlocked` (bool): Unlock status
- `unlockedDate` (DateTime?): Date when unlocked
- `targetValue` (int): Target value to unlock
- `currentValue` (int): Current progress

**Built-in Achievements:**
1. **First Steps** - Complete 1,000 steps
2. **Marathon Walker** - Reach 10,000 steps in a day
3. **Hydration Hero** - Drink 8 glasses of water in a day
4. **Workout Warrior** - Exercise for 60 minutes in a day
5. **Week Streak** - Log fitness data for 7 consecutive days

**Example:**
```dart
final achievement = Achievement(
  id: 'ach_001',
  title: 'Marathon Walker',
  description: 'Reach 10,000 steps in a day',
  iconName: 'running',
  targetValue: 10000,
  currentValue: 8500,
  isUnlocked: false,
);

// When user reaches 10,000 steps
achievement.currentValue = 10000;
achievement.isUnlocked = true;
achievement.unlockedDate = DateTime.now();
```

---

## 6. Provider Implementation

### 6.1 Fitness Provider

**File:** `lib/providers/fitness_provider.dart`

**Purpose:** Central state management for all fitness data operations.

**Key Properties:**
- `_fitnessBox`: Hive box for fitness data storage
- `_profileBox`: Hive box for user profile
- `_achievementBox`: Hive box for achievements
- `_userProfile`: Current user profile instance
- `_fitnessHistory`: List of all fitness records
- `_achievements`: List of all achievements

**Core Methods:**

1. **initialize()**: Opens Hive boxes and loads all data
   ```dart
   await initialize();
   // Loads profile, fitness history, achievements
   ```

2. **getTodayData()**: Returns today's fitness record
   ```dart
   FitnessData? today = getTodayData();
   ```

3. **addOrUpdateTodayData(FitnessData data)**: Adds new activity or updates existing
   ```dart
   await addOrUpdateTodayData(activityData);
   // Automatically checks achievements after update
   ```

4. **updateProfile(UserProfile profile)**: Saves user profile
   ```dart
   await updateProfile(newProfile);
   ```

5. **getLastNDays(int days)**: Gets recent activity records
   ```dart
   List<FitnessData> weekData = getLastNDays(7);
   ```

6. **getWeeklyAverages()**: Calculates average metrics for last 7 days
   ```dart
   Map<String, double> averages = getWeeklyAverages();
   // Returns: {steps: 8500, water: 7, exercise: 25, calories: 450}
   ```

**Achievement Check Logic:**
- Automatically triggered after each activity update
- Compares current values against target values
- Unlocks achievements when targets are met
- Calculates consecutive day streaks

---

## 7. Screen Implementations

### 7.1 Home Screen

**File:** `lib/screens/home_screen.dart`

**Purpose:** Main dashboard displaying daily progress and quick actions.

**Components:**

1. **App Bar:**
   - Displays user greeting: "Hi, [Name]!"
   - Profile icon button (navigates to profile screen)
   - Gradient background

2. **Date Display:**
   - Current date formatted as "Monday, November 6, 2025"

3. **Progress Rings:**
   - Steps progress (goal percentage)
   - Water intake progress
   - Exercise duration progress
   - Color-coded: Primary (Steps), Secondary (Water), Accent (Exercise)

4. **Quick Actions:**
   - Log Activity button (opens activity dialog)
   - Statistics button (navigates to charts)
   - History button (navigates to timeline)
   - Achievements button (navigates to achievements)

5. **Today's Stats Cards:**
   - Calories burned
   - Distance traveled
   - Heart rate
   - Current weight

**Key Features:**
- Pull-to-refresh functionality
- Activity logging dialog with 8 input fields
- Auto-calculation of calories and distance
- Input validation for all fields
- Success/error snackbar notifications

**Activity Dialog Flow:**
1. User taps "Log Activity"
2. Modal bottom sheet opens
3. Enter new activity values (fields start empty)
4. Calories & distance auto-calculate as user types
5. Tap "Add Activity" to save
6. Values are ADDED to existing daily totals
7. Dialog closes with success message

### 7.2 Statistics Screen

**File:** `lib/screens/statistics_screen.dart`

**Purpose:** Data visualization with interactive charts.

**Components:**

1. **Time Period Selector:**
   - Week (7 days)
   - Month (30 days)
   - 3 Months (90 days)
   - Year (365 days)

2. **Line Chart:**
   - X-axis: Days/dates
   - Y-axis: Metric values
   - Interactive touch detection
   - Gradient fill under line
   - Animated transitions

3. **Metric Tabs:**
   - Steps
   - Water
   - Exercise
   - Calories

4. **Summary Statistics:**
   - Average value for period
   - Highest value
   - Total for period
   - Trend indicator (↑/↓)

**Chart Library:** FL Chart
- Responsive scaling
- Custom tooltips
- Smooth animations
- Touch interactions

### 7.3 History Screen

**File:** `lib/screens/history_screen.dart`

**Purpose:** Chronological timeline of all activities.

**Features:**
- Reverse chronological order (newest first)
- Date grouping headers
- Expandable detail cards
- Delete functionality
- Empty state message

**Card Information:**
- Date and day of week
- All 8 metrics displayed
- User notes (if any)
- Swipe-to-delete option

### 7.4 Achievements Screen

**File:** `lib/screens/achievements_screen.dart`

**Purpose:** Display unlockable milestones and progress.

**Layout:**
- Grid view of achievement cards
- Locked achievements shown in grayscale
- Unlocked achievements in full color
- Progress bar for each achievement
- Unlock date displayed

**Visual States:**
- Locked: Gray icon, 0% progress
- In Progress: Color icon, partial progress bar
- Unlocked: Full color, checkmark, unlock date

### 7.5 Profile Screen

**File:** `lib/screens/profile_screen.dart`

**Purpose:** User profile editor with goal customization.

**Sections:**

1. **Profile Header:**
   - Avatar circle
   - User name display
   - Current BMI and category

2. **Personal Information:**
   - Name (text input)
   - Age (number input)
   - Gender (dropdown: Male/Female/Other)
   - Height in cm (decimal input)
   - Target weight in kg (decimal input)
   - Activity level (dropdown: 5 options)

3. **Daily Goals:**
   - Step goal (number input)
   - Water goal in glasses (number input)
   - Exercise goal in minutes (number input)
   - Calorie goal (decimal input)

4. **Save Button:**
   - Validates all inputs
   - Updates provider
   - Shows success notification
   - Returns to previous screen

**Validation Rules:**
- All fields required
- Age: positive integer
- Height/Weight: positive decimals
- Goals: positive integers/decimals

---

## 8. Widget Components

### 8.1 Progress Ring

**File:** `lib/widgets/progress_ring.dart`

**Purpose:** Circular progress indicator with percentage.

**Props:**
- `value` (int): Current value
- `goal` (int): Target value
- `label` (String): Display label
- `color` (Color): Ring color
- `icon` (IconData): Center icon

**Calculation:**
```dart
double percentage = (value / goal * 100).clamp(0, 100);
```

### 8.2 Stat Card

**File:** `lib/widgets/stat_card.dart`

**Purpose:** Metric display card with icon.

**Props:**
- `icon` (IconData): Metric icon
- `label` (String): Metric name
- `value` (String): Formatted value
- `unit` (String): Unit of measurement
- `color` (Color): Theme color

### 8.3 Quick Action Button

**File:** `lib/widgets/quick_action_button.dart`

**Purpose:** Tappable action card.

**Props:**
- `icon` (IconData): Action icon
- `label` (String): Action label
- `color` (Color): Background gradient color
- `onTap` (VoidCallback): Tap handler

---

## 9. Constants and Theming

### 9.1 App Constants

**File:** `lib/utils/constants.dart`

**Color Scheme:**
- Primary: `#6C63FF` (Purple)
- Secondary: `#00D4FF` (Cyan)
- Accent: `#FF6584` (Pink)
- Success: `#4CAF50` (Green)
- Warning: `#FF9800` (Orange)
- Error: `#F44336` (Red)
- Background: `#F8F9FA` (Light Gray)
- Surface: `#FFFFFF` (White)
- Text Primary: `#1A1A1A` (Dark)
- Text Secondary: `#6C757D` (Gray)

**Padding Values:**
- Small: 8.0
- Medium: 16.0
- Large: 24.0

**Text Styles:**
- Heading Large: Poppins 28px Bold
- Heading Medium: Poppins 24px SemiBold
- Heading Small: Poppins 20px SemiBold
- Body Large: Poppins 16px Regular
- Body Medium: Poppins 14px Regular
- Body Small: Poppins 12px Regular

**Gradients:**
- Primary Gradient: Purple to Blue
- Secondary Gradient: Cyan to Blue
- Accent Gradient: Pink to Orange

---

## 10. Auto-Calculation Formulas

### 10.1 Calories Calculation

**Formula:**
```dart
Calories = (Steps × 0.04) + (Exercise Minutes × 5)
```

**Rationale:**
- Average person burns 0.04 calories per step
- Average person burns 5 calories per minute of moderate exercise

**Example:**
```
Steps: 10,000
Exercise: 30 minutes

Calories = (10,000 × 0.04) + (30 × 5)
         = 400 + 150
         = 550 kcal
```

### 10.2 Distance Calculation

**Formula:**
```dart
Distance (km) = Steps ÷ 1312
```

**Rationale:**
- Average step length: 0.762 meters
- 1 kilometer = 1000 meters
- 1000 ÷ 0.762 ≈ 1312 steps per km

**Example:**
```
Steps: 10,000

Distance = 10,000 ÷ 1312
         = 7.62 km
```

---

## 11. Database Schema (Hive)

### Box Structure:

**1. fitnessData Box:**
- Type: `Box<FitnessData>`
- Key: Auto-generated integer
- Value: FitnessData object
- Operations: Add, Update (via put), Delete

**2. userProfile Box:**
- Type: `Box<UserProfile>`
- Key: 0 (single entry)
- Value: UserProfile object
- Operations: Get at index 0, Put at index 0

**3. achievements Box:**
- Type: `Box<Achievement>`
- Key: Auto-generated integer
- Value: Achievement object
- Operations: Add (initial), Update (via save)

### Data Persistence Flow:

1. **App Launch:**
   ```dart
   await Hive.initFlutter();
   Hive.registerAdapter(FitnessDataAdapter());
   Hive.registerAdapter(UserProfileAdapter());
   Hive.registerAdapter(AchievementAdapter());
   ```

2. **Provider Initialization:**
   ```dart
   _fitnessBox = await Hive.openBox<FitnessData>('fitnessData');
   _profileBox = await Hive.openBox<UserProfile>('userProfile');
   _achievementBox = await Hive.openBox<Achievement>('achievements');
   ```

3. **Data Operations:**
   - Add: `await box.add(data)`
   - Update: `await box.putAt(index, data)`
   - Delete: `await data.delete()`
   - Read: `box.getAt(index)` or `box.values.toList()`

---

## 12. Testing Checklist

### Functional Testing:

**Profile Management:**
- ✅ Create new profile with valid data
- ✅ Update existing profile name
- ✅ Verify name updates across all screens
- ✅ Test BMI calculation accuracy
- ✅ Validate all goal inputs (positive numbers only)
- ✅ Test dropdown selections (Gender, Activity Level)

**Activity Logging:**
- ✅ Add first activity of the day
- ✅ Add multiple activities (values should sum)
- ✅ Verify auto-calculations (calories, distance)
- ✅ Test with zero values
- ✅ Test with maximum values (9999+ steps)
- ✅ Verify heart rate and weight overwrite (not sum)
- ✅ Test notes appending with newlines

**Data Persistence:**
- ✅ Close app and reopen - verify data persists
- ✅ Remove app from recents - data should remain
- ✅ Uninstall and reinstall - data should clear
- ✅ Test with multiple days of data

**Statistics & Charts:**
- ✅ Switch between time periods (Week/Month/3M/Year)
- ✅ Switch between metrics (Steps/Water/Exercise/Calories)
- ✅ Verify chart data accuracy
- ✅ Test with empty data (should show message)
- ✅ Test touch interactions on chart

**Achievements:**
- ✅ Unlock "First Steps" (1000 steps)
- ✅ Unlock "Marathon Walker" (10000 steps)
- ✅ Unlock "Hydration Hero" (8 glasses)
- ✅ Unlock "Workout Warrior" (60 min exercise)
- ✅ Unlock "Week Streak" (7 consecutive days)
- ✅ Verify unlock dates are recorded
- ✅ Test progress bar accuracy

**History:**
- ✅ View chronological activity list
- ✅ Verify date grouping
- ✅ Delete activity record
- ✅ Confirm deletion removes from database

### UI/UX Testing:

**Navigation:**
- ✅ All 5 screens accessible
- ✅ Back navigation works correctly
- ✅ Profile screen returns to home after save

**Responsiveness:**
- ✅ Test on different screen sizes
- ✅ Portrait and landscape modes
- ✅ Keyboard appears for text inputs
- ✅ Modal bottom sheet adjusts for keyboard

**Visual:**
- ✅ Progress rings display correct percentages
- ✅ Colors match design system
- ✅ Icons render properly
- ✅ Gradients apply correctly
- ✅ Cards have proper shadows/elevation

**Input Validation:**
- ✅ Empty fields show error
- ✅ Non-numeric input rejected
- ✅ Negative numbers rejected
- ✅ Decimal inputs work for weight/height

### Edge Cases:

- ✅ Profile with age 100+
- ✅ 50,000+ steps in one day
- ✅ 0 water glasses logged
- ✅ Exercise duration 0 minutes
- ✅ Very long notes (1000+ characters)
- ✅ Date boundary crossing (midnight activity)
- ✅ Same-second multiple saves

### Performance Testing:

- ✅ App launches within 3 seconds
- ✅ Smooth scrolling with 100+ history items
- ✅ Charts render without lag
- ✅ No memory leaks after extended use
- ✅ Database operations complete quickly (<500ms)

---

## 13. Known Issues and Limitations

### Current Limitations:
1. **Single User:** App supports only one user profile
2. **No Cloud Sync:** Data stored locally only
3. **No Export:** Cannot export data to CSV/JSON
4. **No Reminders:** No notification system for goals
5. **Manual Input:** No integration with fitness devices/APIs

### Future Enhancements:
1. **Multi-User Support:** Family profiles
2. **Cloud Backup:** Firebase/Supabase integration
3. **Social Features:** Share achievements
4. **Wearable Integration:** Google Fit, Apple Health
5. **AI Insights:** Personalized recommendations
6. **Custom Goals:** User-defined achievements
7. **Dark Mode:** System theme support
8. **Localization:** Multiple language support

---

## 14. Project Statistics

- **Total Lines of Code:** ~2,500
- **Total Files:** 18 Dart files
- **Screens:** 5
- **Widgets:** 3 custom components
- **Models:** 3 data models
- **Providers:** 1 state manager
- **Dependencies:** 9 packages
- **Development Time:** 2-3 weeks
- **Supported Platforms:** Android, iOS
- **Minimum SDK:** Flutter 3.5.4+

---

## 15. Contributors and Credits

**Developer:** [Your Name]  
**Institution:** [Your College/University]  
**Course:** Mobile Application Development  
**Semester:** [Current Semester]  
**Submission Date:** November 6, 2025

**Technologies Used:**
- Flutter SDK 3.5.4
- Dart 3.5.4
- Hive 2.2.3 (Local Database)
- Provider 6.1.1 (State Management)
- FL Chart 0.68.0 (Data Visualization)
- Google Fonts (Typography)
- Font Awesome Flutter (Icons)

**Special Thanks:**
- Flutter Community for excellent documentation
- Hive team for efficient local storage
- FL Chart contributors for beautiful charts
- Stack Overflow community for problem-solving

---

## 16. License

This project is created for educational purposes as part of a college mini-project. Free to use and modify for learning purposes.

---

**END OF DOCUMENTATION**
