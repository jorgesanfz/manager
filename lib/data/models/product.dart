enum ProductCategory {
  shampoo,
  care,
  styling,
  color,
  tools;

  static ProductCategory fromString(String? value) {
    return ProductCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ProductCategory.care,
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.stock,
    this.lowStockThreshold = 3,
    this.description = '',
  });

  final String id;
  final String name;
  final String brand;
  final ProductCategory category;
  final double price;
  final int stock;
  final int lowStockThreshold;
  final String description;

  bool get isLowStock => stock <= lowStockThreshold;

  Product copyWith({
    String? id,
    String? name,
    String? brand,
    ProductCategory? category,
    double? price,
    int? stock,
    int? lowStockThreshold,
    String? description,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'category': category.name,
      'price': price,
      'stock': stock,
      'low_stock_threshold': lowStockThreshold,
      'description': description,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String,
      name: map['name'] as String,
      brand: (map['brand'] as String?) ?? '',
      category: ProductCategory.fromString(map['category'] as String?),
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      stock: (map['stock'] as int?) ?? 0,
      lowStockThreshold: (map['low_stock_threshold'] as int?) ?? 3,
      description: (map['description'] as String?) ?? '',
    );
  }
}
