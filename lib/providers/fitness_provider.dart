import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/fitness_data.dart';
import '../models/user_profile.dart';
import '../models/achievement.dart';
import 'package:uuid/uuid.dart';

class FitnessProvider with ChangeNotifier {
  late Box<FitnessData> _fitnessBox;
  late Box<UserProfile> _profileBox;
  late Box<Achievement> _achievementBox;
  
  UserProfile? _userProfile;
  List<FitnessData> _fitnessHistory = [];
  List<Achievement> _achievements = [];
  
  final _uuid = const Uuid();

  UserProfile get userProfile => _userProfile ?? UserProfile();
  List<FitnessData> get fitnessHistory => _fitnessHistory;
  List<Achievement> get achievements => _achievements;

  Future<void> initialize() async {
    // Don't register adapters here - already done in main.dart
    
    _fitnessBox = await Hive.openBox<FitnessData>('fitnessData');
    _profileBox = await Hive.openBox<UserProfile>('userProfile');
    _achievementBox = await Hive.openBox<Achievement>('achievements');
    
    // Load user profile
    if (_profileBox.isEmpty) {
      _userProfile = UserProfile();
      await _profileBox.add(_userProfile!);
    } else {
      _userProfile = _profileBox.getAt(0);
    }

    // Load fitness history
    _fitnessHistory = _fitnessBox.values.toList();
    _fitnessHistory.sort((a, b) => b.date.compareTo(a.date));

    // Initialize achievements if empty
    if (_achievementBox.isEmpty) {
      await _initializeAchievements();
    }
    _achievements = _achievementBox.values.toList();

    notifyListeners();
  }

  Future<void> _initializeAchievements() async {
    final defaultAchievements = [
      Achievement(
        id: _uuid.v4(),
        title: 'First Steps',
        description: 'Complete your first 1,000 steps',
        iconName: 'walking',
        targetValue: 1000,
      ),
      Achievement(
        id: _uuid.v4(),
        title: 'Marathon Walker',
        description: 'Reach 10,000 steps in a day',
        iconName: 'running',
        targetValue: 10000,
      ),
      Achievement(
        id: _uuid.v4(),
        title: 'Hydration Hero',
        description: 'Drink 8 glasses of water in a day',
        iconName: 'water',
        targetValue: 8,
      ),
      Achievement(
        id: _uuid.v4(),
        title: 'Workout Warrior',
        description: 'Exercise for 60 minutes in a day',
        iconName: 'dumbbell',
        targetValue: 60,
      ),
      Achievement(
        id: _uuid.v4(),
        title: 'Week Streak',
        description: 'Log fitness data for 7 consecutive days',
        iconName: 'fire',
        targetValue: 7,
      ),
    ];

    for (var achievement in defaultAchievements) {
      await _achievementBox.add(achievement);
    }
  }

  FitnessData? getTodayData() {
    final today = DateTime.now();
    try {
      return _fitnessHistory.firstWhere(
        (data) =>
            data.date.year == today.year &&
            data.date.month == today.month &&
            data.date.day == today.day,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> addOrUpdateTodayData(FitnessData data) async {
    final existing = getTodayData();
    
    if (existing != null) {
      // Update existing data - use same key
      final index = _fitnessHistory.indexOf(existing);
      _fitnessHistory[index] = data;
      
      // Find the key of the existing data in Hive box
      final key = _fitnessBox.keys.firstWhere(
        (k) {
          final boxData = _fitnessBox.get(k);
          return boxData != null && 
                 boxData.date.year == existing.date.year &&
                 boxData.date.month == existing.date.month &&
                 boxData.date.day == existing.date.day;
        },
      );
      
      // Update using put with the same key
      await _fitnessBox.put(key, data);
    } else {
      // Add new data
      _fitnessHistory.insert(0, data);
      await _fitnessBox.add(data);
    }

    await _checkAchievements(data);
    notifyListeners();
  }

  Future<void> _checkAchievements(FitnessData data) async {
    bool anyUnlocked = false;

    for (var achievement in _achievements) {
      if (!achievement.isUnlocked) {
        int value = 0;
        
        switch (achievement.title) {
          case 'First Steps':
          case 'Marathon Walker':
            value = data.steps;
            break;
          case 'Hydration Hero':
            value = data.waterGlasses;
            break;
          case 'Workout Warrior':
            value = data.exerciseMinutes;
            break;
          case 'Week Streak':
            value = _calculateStreak();
            break;
        }

        achievement.currentValue = value;
        
        if (value >= achievement.targetValue) {
          achievement.isUnlocked = true;
          achievement.unlockedDate = DateTime.now();
          anyUnlocked = true;
          await achievement.save();
        }
      }
    }

    if (anyUnlocked) notifyListeners();
  }

  int _calculateStreak() {
    if (_fitnessHistory.isEmpty) return 0;
    
    int streak = 1;
    for (int i = 0; i < _fitnessHistory.length - 1; i++) {
      final current = _fitnessHistory[i].date;
      final next = _fitnessHistory[i + 1].date;
      
      final difference = current.difference(next).inDays;
      if (difference == 1) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  Future<void> updateProfile(UserProfile profile) async {
    _userProfile = profile;
    // Update at index 0 (the only profile entry)
    if (_profileBox.isNotEmpty) {
      await _profileBox.putAt(0, _userProfile!);
    } else {
      await _profileBox.add(_userProfile!);
    }
    notifyListeners();
  }

  List<FitnessData> getLastNDays(int days) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _fitnessHistory.where((data) => data.date.isAfter(cutoff)).toList();
  }

  Map<String, double> getWeeklyAverages() {
    final weekData = getLastNDays(7);
    if (weekData.isEmpty) {
      return {
        'steps': 0,
        'water': 0,
        'exercise': 0,
        'calories': 0,
      };
    }

    return {
      'steps': weekData.map((d) => d.steps).reduce((a, b) => a + b) / weekData.length,
      'water': weekData.map((d) => d.waterGlasses).reduce((a, b) => a + b) / weekData.length,
      'exercise': weekData.map((d) => d.exerciseMinutes).reduce((a, b) => a + b) / weekData.length,
      'calories': weekData.map((d) => d.caloriesBurned).reduce((a, b) => a + b) / weekData.length,
    };
  }

  Future<void> deleteData(FitnessData data) async {
    _fitnessHistory.remove(data);
    await data.delete();
    notifyListeners();
  }

  Future<void> clearAllData() async {
    await _fitnessBox.clear();
    _fitnessHistory.clear();
    notifyListeners();
  }
}
