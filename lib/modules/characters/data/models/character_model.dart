import '../../domain/entities/character_entity.dart';

// Data-layer model for a character.
// Extends the domain entity and adds mapping to/from API JSON and cache JSON.
class CharacterModel extends CharacterEntity {
  const CharacterModel({
    required super.id,
    required super.name,
    required super.status,
    required super.species,
    required super.image,
    required super.locationName,
  });

  factory CharacterModel.fromJson(Map<String, dynamic> json) {
    // API JSON contains nested location object: { location: { name: ... } }
    return CharacterModel(
      id: json['id'] as int,
      name: (json['name'] as String?) ?? '',
      status: (json['status'] as String?) ?? '',
      species: (json['species'] as String?) ?? '',
      image: (json['image'] as String?) ?? '',
      locationName: (json['location'] is Map)
          ? ((json['location']['name'] as String?) ?? '')
          : ((json['locationName'] as String?) ?? ''),
    );
  }

  Map<String, dynamic> toCacheJson() {
    // Cache JSON is a flat structure for easier persistence.
    return <String, dynamic>{
      'id': id,
      'name': name,
      'status': status,
      'species': species,
      'image': image,
      'locationName': locationName,
    };
  }

  factory CharacterModel.fromCacheJson(Map<String, dynamic> json) {
    // Read model from cached flat JSON.
    return CharacterModel(
      id: json['id'] as int,
      name: (json['name'] as String?) ?? '',
      status: (json['status'] as String?) ?? '',
      species: (json['species'] as String?) ?? '',
      image: (json['image'] as String?) ?? '',
      locationName: (json['locationName'] as String?) ?? '',
    );
  }
}
