/// Model data destinasi wisata (Peran 1: Model & Data).
class DestinationModel {
  final int? id;
  final String name;
  final String category;
  final String location;
  final int ticketPrice;
  final String description;

  const DestinationModel({
    this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.ticketPrice,
    this.description = '',
  });

  factory DestinationModel.fromMap(Map<String, Object?> map) {
    return DestinationModel(
      id: map['id'] as int?,
      name: (map['name'] as String?) ?? '',
      category: (map['category'] as String?) ?? '',
      location: (map['location'] as String?) ?? '',
      ticketPrice: (map['ticket_price'] as num?)?.toInt() ?? 0,
      description: (map['description'] as String?) ?? '',
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'location': location,
      'ticket_price': ticketPrice,
      'description': description,
    };
  }

  DestinationModel copyWith({
    int? id,
    String? name,
    String? category,
    String? location,
    int? ticketPrice,
    String? description,
  }) {
    return DestinationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      location: location ?? this.location,
      ticketPrice: ticketPrice ?? this.ticketPrice,
      description: description ?? this.description,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DestinationModel &&
          other.id == id &&
          other.name == name &&
          other.category == category &&
          other.location == location &&
          other.ticketPrice == ticketPrice &&
          other.description == description;

  @override
  int get hashCode =>
      Object.hash(id, name, category, location, ticketPrice, description);

  @override
  String toString() => 'DestinationModel(id: $id, name: $name, '
      'category: $category, location: $location, price: $ticketPrice)';
}
