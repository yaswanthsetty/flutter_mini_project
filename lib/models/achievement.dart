import 'package:hive/hive.dart';

part 'achievement.g.dart';

@HiveType(typeId: 2)
class Achievement extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String iconName;

  @HiveField(4)
  bool isUnlocked;

  @HiveField(5)
  DateTime? unlockedDate;

  @HiveField(6)
  int targetValue;

  @HiveField(7)
  int currentValue;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    this.isUnlocked = false,
    this.unlockedDate,
    required this.targetValue,
    this.currentValue = 0,
  });

  double get progress => currentValue / targetValue;
}
