// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mood_log_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MoodLogModelAdapter extends TypeAdapter<MoodLogModel> {
  @override
  final int typeId = 4;

  @override
  MoodLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MoodLogModel(
      moodScore: fields[0] as int,
      date: fields[1] as DateTime,
      note: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, MoodLogModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.moodScore)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MoodLogModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
