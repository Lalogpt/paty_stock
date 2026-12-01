class FurnitureItem {
  final String id;
  final String name;
  final String category; // 'Sillas', 'Mesas', 'Carpas', 'Mantelería', 'Pistas & Iluminación', 'Vajillas & Cristalería'
  final String description;
  final double pricePerDay; // in MXN
  final int totalStock;
  final int availableStock;
  final int maintenanceStock; // En Reparación
  final double replacementFee; // Costo por reposición/daño
  final int cleaningHours; // Tiempo de mantenimiento/limpieza
  final String imageUrl;
  final String warehouseId;
  final bool isPackage;

  FurnitureItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.pricePerDay,
    required this.totalStock,
    required this.availableStock,
    this.maintenanceStock = 0,
    this.replacementFee = 0.0,
    this.cleaningHours = 2,
    required this.imageUrl,
    this.warehouseId = 'bodega_metepec_01',
    this.isPackage = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'pricePerDay': pricePerDay,
      'totalStock': totalStock,
      'availableStock': availableStock,
      'maintenanceStock': maintenanceStock,
      'replacementFee': replacementFee,
      'cleaningHours': cleaningHours,
      'imageUrl': imageUrl,
      'warehouseId': warehouseId,
      'isPackage': isPackage,
    };
  }

  factory FurnitureItem.fromMap(Map<String, dynamic> map, String id) {
    return FurnitureItem(
      id: id,
      name: map['name'] ?? '',
      category: map['category'] ?? 'General',
      description: map['description'] ?? '',
      pricePerDay: (map['pricePerDay'] ?? 0.0).toDouble(),
      totalStock: map['totalStock'] ?? 0,
      availableStock: map['availableStock'] ?? 0,
      maintenanceStock: map['maintenanceStock'] ?? 0,
      replacementFee: (map['replacementFee'] ?? 0.0).toDouble(),
      cleaningHours: map['cleaningHours'] ?? 2,
      imageUrl: map['imageUrl'] ?? '',
      warehouseId: map['warehouseId'] ?? 'bodega_metepec_01',
      isPackage: map['isPackage'] ?? false,
    );
  }

  FurnitureItem copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    double? pricePerDay,
    int? totalStock,
    int? availableStock,
    int? maintenanceStock,
    double? replacementFee,
    int? cleaningHours,
    String? imageUrl,
    String? warehouseId,
    bool? isPackage,
  }) {
    return FurnitureItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      totalStock: totalStock ?? this.totalStock,
      availableStock: availableStock ?? this.availableStock,
      maintenanceStock: maintenanceStock ?? this.maintenanceStock,
      replacementFee: replacementFee ?? this.replacementFee,
      cleaningHours: cleaningHours ?? this.cleaningHours,
      imageUrl: imageUrl ?? this.imageUrl,
      warehouseId: warehouseId ?? this.warehouseId,
      isPackage: isPackage ?? this.isPackage,
    );
  }
}
