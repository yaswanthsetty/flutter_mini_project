// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fitness_data.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FitnessDataAdapter extends TypeAdapter<FitnessData> {
  @override
  final int typeId = 0;

  @override
  FitnessData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FitnessData(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      steps: fields[2] as int,
      waterGlasses: fields[3] as int,
      caloriesBurned: fields[4] as double,
      exerciseMinutes: fields[5] as int,
      distance: fields[6] as double,
      heartRate: fields[7] as int,
      weight: fields[8] as double,
      notes: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, FitnessData obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.steps)
      ..writeByte(3)
      ..write(obj.waterGlasses)
      ..writeByte(4)
      ..write(obj.caloriesBurned)
      ..writeByte(5)
      ..write(obj.exerciseMinutes)
      ..writeByte(6)
      ..write(obj.distance)
      ..writeByte(7)
      ..write(obj.heartRate)
      ..writeByte(8)
      ..write(obj.weight)
      ..writeByte(9)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FitnessDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
