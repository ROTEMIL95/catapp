// lib/data/models/cat_breed_model.dart

/// Represents a cat breed entity from The Cat API
///
/// This model strictly types all fields and handles the API response structure
/// including nested objects like 'image'. All fields are immutable (final).
class CatBreed {
  /// Unique identifier for the breed (e.g., "abys", "beng")
  final String id;

  /// Display name of the breed (e.g., "Abyssinian", "Bengal")
  final String name;

  /// Detailed description of the breed's characteristics and history
  final String description;

  /// Comma-separated personality traits (e.g., "Active, Energetic, Intelligent")
  final String temperament;

  /// URL to the breed's image (nullable - some breeds may not have images)
  final String? imageUrl;

  /// Country or region of origin (optional)
  final String? origin;

  /// Life expectancy range (e.g., "14 - 15") (optional)
  final String? lifeSpan;

  /// Wikipedia article URL for the breed (optional)
  final String? wikipediaUrl;

  const CatBreed({
    required this.id,
    required this.name,
    required this.description,
    required this.temperament,
    this.imageUrl,
    this.origin,
    this.lifeSpan,
    this.wikipediaUrl,
  });

  /// Factory constructor to create a CatBreed from JSON
  ///
  /// Handles the nested 'image' object and safely extracts the URL.
  /// All type casts are explicit - NO dynamic types used.
  factory CatBreed.fromJson(Map<String, dynamic> json) {
    // Safely extract image URL from nested object
    String? extractedImageUrl;
    if (json['image'] != null) {
      final imageData = json['image'] as Map<String, dynamic>;
      extractedImageUrl = imageData['url'] as String?;
    }

    return CatBreed(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      temperament: json['temperament'] as String? ?? '',
      imageUrl: extractedImageUrl,
      origin: json['origin'] as String?,
      lifeSpan: json['life_span'] as String?,
      wikipediaUrl: json['wikipedia_url'] as String?,
    );
  }

  /// Converts the CatBreed instance to JSON
  ///
  /// Useful for caching or sending data back to an API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'temperament': temperament,
      'image_url': imageUrl,
      'origin': origin,
      'life_span': lifeSpan,
      'wikipedia_url': wikipediaUrl,
    };
  }

  /// Create a copy of this CatBreed with modified fields
  ///
  /// Useful for state updates or testing
  CatBreed copyWith({
    String? id,
    String? name,
    String? description,
    String? temperament,
    String? imageUrl,
    String? origin,
    String? lifeSpan,
    String? wikipediaUrl,
  }) {
    return CatBreed(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      temperament: temperament ?? this.temperament,
      imageUrl: imageUrl ?? this.imageUrl,
      origin: origin ?? this.origin,
      lifeSpan: lifeSpan ?? this.lifeSpan,
      wikipediaUrl: wikipediaUrl ?? this.wikipediaUrl,
    );
  }

  @override
  String toString() {
    return 'CatBreed(id: $id, name: $name, imageUrl: $imageUrl)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CatBreed && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
