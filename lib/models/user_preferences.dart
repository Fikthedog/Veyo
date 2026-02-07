import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class UserPreferences extends HiveObject {
  @HiveField(0)
  String? name;

  @HiveField(1)
  List<String> allergies; // e.g., ['dairy', 'lactose', 'peanuts']

  @HiveField(2)
  List<String> preferences; // e.g., ['vegan', 'gluten-free']

  @HiveField(3)
  bool darkMode;

  UserPreferences({
    this.name,
    this.allergies = const [],
    this.preferences = const [],
    this.darkMode = false,
  });
}

class UserPreferencesAdapter extends TypeAdapter<UserPreferences> {
  @override
  final int typeId = 1;

  @override
  UserPreferences read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final field = reader.readByte();
      fields[field] = reader.read();
    }
    return UserPreferences(
      name: fields[0] as String?,
      allergies: (fields[1] as List?)?.cast<String>() ?? [],
      preferences: (fields[2] as List?)?.cast<String>() ?? [],
      darkMode: (fields[3] as bool?) ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, UserPreferences obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.allergies)
      ..writeByte(2)
      ..write(obj.preferences)
      ..writeByte(3)
      ..write(obj.darkMode);
  }
}
