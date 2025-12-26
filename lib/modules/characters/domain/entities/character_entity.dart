// Domain entity representing a character.
// This is a pure data object (no JSON, no Flutter dependencies) used by
// presentation/domain layers.
class CharacterEntity {
  final int id;
  final String name;
  final String status;
  final String species;
  final String image;
  final String locationName;

  const CharacterEntity({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.image,
    required this.locationName,
  });
}
