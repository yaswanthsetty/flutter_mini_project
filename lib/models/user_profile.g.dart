// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 1;

  @override
  UserProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProfile(
      name: fields[0] as String,
      age: fields[1] as int,
      height: fields[2] as double,
      targetWeight: fields[3] as double,
      stepGoal: fields[4] as int,
      waterGoal: fields[5] as int,
      exerciseGoal: fields[6] as int,
      calorieGoal: fields[7] as double,
      gender: fields[8] as String,
      activityLevel: fields[9] as String,
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.age)
      ..writeByte(2)
      ..write(obj.height)
      ..writeByte(3)
      ..write(obj.targetWeight)
      ..writeByte(4)
      ..write(obj.stepGoal)
      ..writeByte(5)
      ..write(obj.waterGoal)
      ..writeByte(6)
      ..write(obj.exerciseGoal)
      ..writeByte(7)
      ..write(obj.calorieGoal)
      ..writeByte(8)
      ..write(obj.gender)
      ..writeByte(9)
      ..write(obj.activityLevel);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
