// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'addiction_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AddictionTypeAdapter extends TypeAdapter<AddictionType> {
  @override
  final int typeId = 1;

  @override
  AddictionType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return AddictionType.smoking;
      case 1:
        return AddictionType.alcohol;
      case 2:
        return AddictionType.screenTime;
      case 3:
        return AddictionType.gaming;
      default:
        return AddictionType.smoking;
    }
  }

  @override
  void write(BinaryWriter writer, AddictionType obj) {
    switch (obj) {
      case AddictionType.smoking:
        writer.writeByte(0);
        break;
      case AddictionType.alcohol:
        writer.writeByte(1);
        break;
      case AddictionType.screenTime:
        writer.writeByte(2);
        break;
      case AddictionType.gaming:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AddictionTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AddictionLogModelAdapter extends TypeAdapter<AddictionLogModel> {
  @override
  final int typeId = 2;

  @override
  AddictionLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AddictionLogModel(
      type: fields[0] as AddictionType,
      date: fields[1] as DateTime,
      relapsed: fields[2] as bool,
      quantity: fields[3] as double,
      note: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, AddictionLogModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.type)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.relapsed)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AddictionLogModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
