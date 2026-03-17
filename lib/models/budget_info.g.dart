// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_info.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BudgetInfoAdapter extends TypeAdapter<BudgetInfo> {
  @override
  final int typeId = 1;

  @override
  BudgetInfo read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BudgetInfo(
      totalBudget: fields[0] as double,
    );
  }

  @override
  void write(BinaryWriter writer, BudgetInfo obj) {
    writer
      ..writeByte(1)
      ..writeByte(0)
      ..write(obj.totalBudget);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BudgetInfoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
