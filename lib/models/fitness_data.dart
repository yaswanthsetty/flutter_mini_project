import 'package:hive/hive.dart';

part 'fitness_data.g.dart';

@HiveType(typeId: 0)
class FitnessData extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  int steps;

  @HiveField(3)
  int waterGlasses;

  @HiveField(4)
  double caloriesBurned;

  @HiveField(5)
  int exerciseMinutes;

  @HiveField(6)
  double distance; // in km

  @HiveField(7)
  int heartRate;

  @HiveField(8)
  double weight; // in kg

  @HiveField(9)
  String? notes;

  FitnessData({
    required this.id,
    required this.date,
    this.steps = 0,
    this.waterGlasses = 0,
    this.caloriesBurned = 0,
    this.exerciseMinutes = 0,
    this.distance = 0,
    this.heartRate = 0,
    this.weight = 0,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'steps': steps,
      'waterGlasses': waterGlasses,
      'caloriesBurned': caloriesBurned,
      'exerciseMinutes': exerciseMinutes,
      'distance': distance,
      'heartRate': heartRate,
      'weight': weight,
      'notes': notes,
    };
  }

  factory FitnessData.fromJson(Map<String, dynamic> json) {
    return FitnessData(
      id: json['id'],
      date: DateTime.parse(json['date']),
      steps: json['steps'] ?? 0,
      waterGlasses: json['waterGlasses'] ?? 0,
      caloriesBurned: json['caloriesBurned'] ?? 0,
      exerciseMinutes: json['exerciseMinutes'] ?? 0,
      distance: json['distance'] ?? 0,
      heartRate: json['heartRate'] ?? 0,
      weight: json['weight'] ?? 0,
      notes: json['notes'],
    );
  }
}
