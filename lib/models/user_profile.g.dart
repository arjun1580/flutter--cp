// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 7;

  @override
  UserProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProfile(
      profileType: fields[0] as String,
      monitoredApps: (fields[1] as List).cast<String>(),
      appLimits: (fields[2] as Map).cast<String, int>(),
      interventionMode: fields[3] as String,
      sleepStartHour: fields[4] as int,
      sleepStartMinute: fields[5] as int,
      sleepEndHour: fields[6] as int,
      sleepEndMinute: fields[7] as int,
      aiCoachEnabled: fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.profileType)
      ..writeByte(1)
      ..write(obj.monitoredApps)
      ..writeByte(2)
      ..write(obj.appLimits)
      ..writeByte(3)
      ..write(obj.interventionMode)
      ..writeByte(4)
      ..write(obj.sleepStartHour)
      ..writeByte(5)
      ..write(obj.sleepStartMinute)
      ..writeByte(6)
      ..write(obj.sleepEndHour)
      ..writeByte(7)
      ..write(obj.sleepEndMinute)
      ..writeByte(8)
      ..write(obj.aiCoachEnabled);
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
