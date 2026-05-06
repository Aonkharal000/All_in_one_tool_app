// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timer_preset_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TimerPresetModelAdapter extends TypeAdapter<TimerPresetModel> {
  @override
  final int typeId = 3;

  @override
  TimerPresetModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TimerPresetModel(
      title: fields[0] as String,
      durationInSeconds: fields[1] as int,
      iconPath: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, TimerPresetModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.durationInSeconds)
      ..writeByte(2)
      ..write(obj.iconPath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimerPresetModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
