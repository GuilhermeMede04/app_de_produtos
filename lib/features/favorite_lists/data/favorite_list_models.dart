class FavoriteList {
  final int id;
  final String name;
  final String iconType;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FavoriteList({
    required this.id,
    required this.name,
    required this.iconType,
    required this.createdAt,
    required this.updatedAt,
  });

  FavoriteList copyWith({
    int? id,
    String? name,
    String? iconType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FavoriteList(
      id: id ?? this.id,
      name: name ?? this.name,
      iconType: iconType ?? this.iconType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class FavoriteItem {
  final int id;
  final int favoriteListId;
  final int? productId;
  final String productName;
  final double price;
  final String? imageUrl;
  final String? category;
  final int quantity;
  final DateTime createdAt;

  const FavoriteItem({
    required this.id,
    required this.favoriteListId,
    required this.productId,
    required this.productName,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.quantity,
    required this.createdAt,
  });

  FavoriteItem copyWith({
    int? id,
    int? favoriteListId,
    int? productId,
    String? productName,
    double? price,
    String? imageUrl,
    String? category,
    int? quantity,
    DateTime? createdAt,
  }) {
    return FavoriteItem(
      id: id ?? this.id,
      favoriteListId: favoriteListId ?? this.favoriteListId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
