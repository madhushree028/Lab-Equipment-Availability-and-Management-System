enum EquipmentStatus { available, lowStock, issued, damaged }

class Equipment {
  Equipment({
    required this.id,
    required this.name,
    required this.quantity,
    required this.availableQuantity,
    this.damagedQuantity = 0,
    this.imageUrl,
    this.category = 'Chemistry Lab',
    this.location = 'Main Storage Cabinet A',
  });

  final String id;
  String name;
  int quantity;
  int availableQuantity;
  int damagedQuantity;
  String? imageUrl;
  String category;
  String location;

  EquipmentStatus get status {
    if (damagedQuantity >= quantity) return EquipmentStatus.damaged;
    if (availableQuantity <= 0) return EquipmentStatus.issued;
    return EquipmentStatus.available;
  }

  Equipment copy() => Equipment(
        id: id,
        name: name,
        quantity: quantity,
        availableQuantity: availableQuantity,
        damagedQuantity: damagedQuantity,
        imageUrl: imageUrl,
        category: category,
        location: location,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'availableQuantity': availableQuantity,
        'damagedQuantity': damagedQuantity,
        'imageUrl': imageUrl,
        'category': category,
        'location': location,
      };

  factory Equipment.fromMap(Map<String, dynamic> map) => Equipment(
        id: map['id'] as String,
        name: map['name'] as String,
        quantity: map['quantity'] as int,
        availableQuantity: map['availableQuantity'] as int,
        damagedQuantity: (map['damagedQuantity'] as int?) ?? 0,
        imageUrl: map['imageUrl'] as String?,
        category: (map['category'] as String?) ?? 'Chemistry Lab',
        location: (map['location'] as String?) ?? 'Main Storage Cabinet A',
      );
}