import 'package:hive/hive.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 1)
class UserProfile extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  int age;

  @HiveField(2)
  double height; // in cm

  @HiveField(3)
  double targetWeight; // in kg

  @HiveField(4)
  int stepGoal;

  @HiveField(5)
  int waterGoal;

  @HiveField(6)
  int exerciseGoal; // in minutes

  @HiveField(7)
  double calorieGoal;

  @HiveField(8)
  String gender;

  @HiveField(9)
  String activityLevel;

  UserProfile({
    this.name = 'User',
    this.age = 25,
    this.height = 170,
    this.targetWeight = 70,
    this.stepGoal = 10000,
    this.waterGoal = 8,
    this.exerciseGoal = 30,
    this.calorieGoal = 2000,
    this.gender = 'Other',
    this.activityLevel = 'Moderate',
  });

  double calculateBMI(double currentWeight) {
    double heightInMeters = height / 100;
    return currentWeight / (heightInMeters * heightInMeters);
  }

  String getBMICategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }
}
