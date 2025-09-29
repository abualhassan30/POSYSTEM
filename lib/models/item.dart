class Item {
  final String id;
  final String name;
  final String itemClass;
  final double standardPrice;
  final String category; // Fish or Raw Material
  final DateTime createdAt;
  final bool isActive;

  Item({
    required this.id,
    required this.name,
    required this.itemClass,
    required this.standardPrice,
    required this.category,
    required this.createdAt,
    this.isActive = true,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      name: json['name'],
      itemClass: json['itemClass'],
      standardPrice: json['standardPrice'].toDouble(),
      category: json['category'],
      createdAt: DateTime.parse(json['createdAt']),
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'itemClass': itemClass,
      'standardPrice': standardPrice,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  Item copyWith({
    String? id,
    String? name,
    String? itemClass,
    double? standardPrice,
    String? category,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      itemClass: itemClass ?? this.itemClass,
      standardPrice: standardPrice ?? this.standardPrice,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

enum ItemCategory {
  fish,
  rawMaterial;

  String get displayName {
    switch (this) {
      case ItemCategory.fish:
        return 'Fish';
      case ItemCategory.rawMaterial:
        return 'Raw Material';
    }
  }
}

class PriceVariance {
  final double standardPrice;
  final double currentPrice;
  final double difference;
  final double percentage;
  final PriceFlag flag;

  PriceVariance({
    required this.standardPrice,
    required this.currentPrice,
  }) : difference = currentPrice - standardPrice,
       percentage = standardPrice != 0 ? ((currentPrice - standardPrice) / standardPrice) * 100 : 0,
       flag = _calculateFlag(standardPrice, currentPrice);

  static PriceFlag _calculateFlag(double standard, double current) {
    if (current > standard) {
      return PriceFlag.red;
    } else if (current < standard) {
      return PriceFlag.green;
    } else {
      return PriceFlag.neutral;
    }
  }
}

enum PriceFlag {
  red,
  green,
  neutral;

  String get displayName {
    switch (this) {
      case PriceFlag.red:
        return 'Red Flag';
      case PriceFlag.green:
        return 'Green Flag';
      case PriceFlag.neutral:
        return 'Neutral';
    }
  }
}
