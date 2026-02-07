// GENERATED CODE - manual Hive TypeAdapter for Scan
// DO NOT EDIT BY HAND unless you know what you're doing.
import 'package:hive/hive.dart';
import 'scan.dart';

class ScanAdapter extends TypeAdapter<Scan> {
  @override
  final int typeId = 0;

  @override
  Scan read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final field = reader.readByte();
      fields[field] = reader.read();
    }
    return Scan(
      barcode: fields[0] as String,
      name: fields[1] as String,
      brand: fields[2] as String,
      additives: (fields[3] as List).cast<String>(),
      calories: (fields[4] as num).toDouble(),
      timestamp: fields[5] as DateTime,
      quantity: fields[6] as int,
      nutrients: (fields[7] as List?)?.cast<String>() ?? <String>[],
      imageUrl: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Scan obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.barcode)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.brand)
      ..writeByte(3)
      ..write(obj.additives)
      ..writeByte(4)
      ..write(obj.calories)
      ..writeByte(5)
      ..write(obj.timestamp)
      ..writeByte(6)
      ..write(obj.quantity)
      ..writeByte(7)
      ..write(obj.nutrients)
      ..writeByte(8)
      ..write(obj.imageUrl);
  }
}
