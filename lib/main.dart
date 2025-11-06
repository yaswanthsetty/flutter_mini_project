import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/fitness_provider.dart';
import 'screens/home_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/history_screen.dart';
import 'screens/achievements_screen.dart';
import 'screens/profile_screen.dart';
import 'utils/constants.dart';
import 'models/fitness_data.dart';
import 'models/user_profile.dart';
import 'models/achievement.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register adapters BEFORE creating provider
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(FitnessDataAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(UserProfileAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(AchievementAdapter());
  }
  
  runApp(const FitStepsProApp());
}

class FitStepsProApp extends StatelessWidget {
  const FitStepsProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => FitnessProvider(),
      child: MaterialApp(
        title: 'FitSteps Pro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: AppColors.background,
          textTheme: GoogleFonts.poppinsTextTheme(),
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            primary: AppColors.primary,
            secondary: AppColors.secondary,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: true,
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/statistics': (context) => const StatisticsScreen(),
          '/history': (context) => const HistoryScreen(),
          '/achievements': (context) => const AchievementsScreen(),
          '/profile': (context) => const ProfileScreen(),
        },
      ),
    );
  }
}

//-----------------------------------
// SCREEN 1: Main Screen
//-----------------------------------
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Reference to Hive box
  final _fitnessBox = Hive.box('fitnessBox');
  
  // State variables to hold the current totals
  int _currentSteps = 0;
  int _currentWater = 0;

  @override
  void initState() {
    super.initState();
    // Load saved data from Hive when app starts
    _loadData();
  }

  // Load data from Hive
  void _loadData() {
    setState(() {
      _currentSteps = _fitnessBox.get('steps', defaultValue: 0);
      _currentWater = _fitnessBox.get('water', defaultValue: 0);
    });
  }

  // Save data to Hive
  void _saveData() {
    _fitnessBox.put('steps', _currentSteps);
    _fitnessBox.put('water', _currentWater);
  }

  // Reset data
  void _resetData() {
    setState(() {
      _currentSteps = 0;
      _currentWater = 0;
      _saveData();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data reset successfully!')),
    );
  }

  // Function to navigate to the AddScreen and wait for a result
  void _navigateToAddScreen(BuildContext context) async {
    // Wait for the AddScreen to 'pop' and return data
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddScreen()),
    );

    // When it returns, check if data was actually sent
    if (result != null && result is Map<String, int>) {
      setState(() {
        // Add the new values to the current totals
        _currentSteps += result['steps'] ?? 0;
        _currentWater += result['water'] ?? 0;
        // Save to Hive after updating
        _saveData();
      });
    }
  }

  // Function to navigate to the SummaryScreen and pass current data
  void _navigateToSummaryScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SummaryScreen(
          stepsTaken: _currentSteps,
          waterTaken: _currentWater,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FitSteps Home'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text(
                'Your Progress Today:',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              // Display the current step and water counts
              Text(
                'Steps: $_currentSteps',
                style: const TextStyle(fontSize: 22),
              ),
              const SizedBox(height: 15),
              Text(
                'Water: $_currentWater Glasses',
                style: const TextStyle(fontSize: 22),
              ),
              const SizedBox(height: 50),
              // Button 1: Add
              ElevatedButton(
                onPressed: () => _navigateToAddScreen(context),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Add Data'),
              ),
              const SizedBox(height: 15),
              // Button 2: Summary
              ElevatedButton(
                onPressed: () => _navigateToSummaryScreen(context),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('View Summary'),
              ),
              const SizedBox(height: 15),
              // Button 3: Reset
              ElevatedButton(
                onPressed: _resetData,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.red,
                ),
                child: const Text('Reset All Data'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//-----------------------------------
// SCREEN 2: Add Screen
//-----------------------------------
class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  // Controllers to get text from TextFields
  final _stepsController = TextEditingController();
  final _waterController = TextEditingController();

  // Function to send data back to MainScreen
  void _saveData() {
    // Parse text to integers, defaulting to 0 if empty or invalid
    final int steps = int.tryParse(_stepsController.text) ?? 0;
    final int water = int.tryParse(_waterController.text) ?? 0;

    // Pop the screen and send a Map containing the data back
    Navigator.pop(context, {
      'steps': steps,
      'water': water,
    });
  }

  @override
  void dispose() {
    // Clean up controllers when the widget is removed
    _stepsController.dispose();
    _waterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Your Data'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _stepsController,
              decoration: const InputDecoration(
                labelText: 'Enter Steps Taken',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _waterController,
              decoration: const InputDecoration(
                labelText: 'Enter Glasses of Water',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _saveData, // Call the save function
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

//-----------------------------------
// SCREEN 3: Summary Screen
//-----------------------------------
class SummaryScreen extends StatelessWidget {
  // Goals as requested
  final int stepGoal = 7000;
  final int waterGoal = 7;

  // Data passed from MainScreen
  final int stepsTaken;
  final int waterTaken;

  const SummaryScreen({
    super.key,
    required this.stepsTaken,
    required this.waterTaken,
  });

  // Helper function to create the progress message
  String _getStepMessage() {
    // Logic: Subtracting to find the remaining amount
    int stepsRemaining = stepGoal - stepsTaken;

    if (stepsRemaining <= 0) {
      return 'Great job! You reached your step goal!';
    } else {
      return 'Keep going! You have $stepsRemaining steps left.';
    }
  }

  String _getWaterMessage() {
    // Logic: Subtracting to find the remaining amount
    int waterRemaining = waterGoal - waterTaken;

    if (waterRemaining <= 0) {
      return 'Awesome! You hit your water target!';
    } else {
      return 'You only need $waterRemaining more glasses of water.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Summary'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Step Progress:',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
              const SizedBox(height: 10),
              // Display the message based on subtraction logic
              Text(
                _getStepMessage(),
                style: const TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              Text(
                'Water Progress:',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[800],
                ),
              ),
              const SizedBox(height: 10),
              // Display the message based on subtraction logic
              Text(
                _getWaterMessage(),
                style: const TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}