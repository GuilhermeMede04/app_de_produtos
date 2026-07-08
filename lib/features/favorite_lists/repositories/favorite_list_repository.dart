import 'package:drift/drift.dart';
import '../../../core/database/app_database.dart';
import '../data/favorite_list_models.dart';

abstract class FavoriteListRepository {
  Future<int> createList(String name, String iconType);
  Future<List<FavoriteList>> getLists();
  Stream<List<FavoriteList>> watchLists();
  Future<void> updateList(int id, {String? name, String? iconType});
  Future<void> deleteList(int id);

  Future<int> addItemToList({
    required int favoriteListId,
    int? productId,
    required String productName,
    required double price,
    String? imageUrl,
    String? category,
    required int quantity,
  });
  Future<List<FavoriteItem>> getItemsByList(int favoriteListId);
  Stream<List<FavoriteItem>> watchItemsByList(int favoriteListId);
  Future<void> updateItemQuantity(int itemId, int quantity);
  Future<void> deleteItem(int itemId);
  Future<void> clearItemsFromList(int favoriteListId);
}

class DriftFavoriteListRepository implements FavoriteListRepository {
  final AppDatabase _db;

  DriftFavoriteListRepository(this._db);

  FavoriteList _mapDbListToDomain(DbFavoriteList row) {
    return FavoriteList(
      id: row.id,
      name: row.name,
      iconType: row.iconType,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  FavoriteItem _mapDbItemToDomain(DbFavoriteItem row) {
    return FavoriteItem(
      id: row.id,
      favoriteListId: row.favoriteListId,
      productId: row.productId,
      productName: row.productName,
      price: row.price,
      imageUrl: row.imageUrl,
      category: row.category,
      quantity: row.quantity,
      createdAt: row.createdAt,
    );
  }

  @override
  Future<int> createList(String name, String iconType) {
    final now = DateTime.now();
    return _db.into(_db.favoriteLists).insert(
      FavoriteListsCompanion.insert(
        name: name,
        iconType: iconType,
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<List<FavoriteList>> getLists() async {
    final rows = await _db.select(_db.favoriteLists).get();
    return rows.map(_mapDbListToDomain).toList();
  }

  @override
  Stream<List<FavoriteList>> watchLists() {
    return _db.select(_db.favoriteLists).watch().map(
          (rows) => rows.map(_mapDbListToDomain).toList(),
        );
  }

  @override
  Future<void> updateList(int id, {String? name, String? iconType}) async {
    final now = DateTime.now();
    await (_db.update(_db.favoriteLists)..where((tbl) => tbl.id.equals(id))).write(
      FavoriteListsCompanion(
        name: name != null ? Value(name) : const Value.absent(),
        iconType: iconType != null ? Value(iconType) : const Value.absent(),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> deleteList(int id) async {
    // Cascade delete manually to be safe and clean
    await (_db.delete(_db.favoriteItems)..where((tbl) => tbl.favoriteListId.equals(id))).go();
    await (_db.delete(_db.favoriteLists)..where((tbl) => tbl.id.equals(id))).go();
  }

  @override
  Future<int> addItemToList({
    required int favoriteListId,
    int? productId,
    required String productName,
    required double price,
    String? imageUrl,
    String? category,
    required int quantity,
  }) async {
    final qty = quantity < 1 ? 1 : quantity;

    DbFavoriteItem? existing;
    if (productId != null) {
      existing = await (_db.select(_db.favoriteItems)
            ..where((tbl) => tbl.favoriteListId.equals(favoriteListId) & tbl.productId.equals(productId)))
          .getSingleOrNull();
    } else {
      existing = await (_db.select(_db.favoriteItems)
            ..where((tbl) => tbl.favoriteListId.equals(favoriteListId) & tbl.productName.equals(productName)))
          .getSingleOrNull();
    }

    if (existing != null) {
      final newQty = existing.quantity + qty;
      await (_db.update(_db.favoriteItems)..where((tbl) => tbl.id.equals(existing!.id))).write(
        FavoriteItemsCompanion(
          quantity: Value(newQty),
        ),
      );
      return existing.id;
    } else {
      final now = DateTime.now();
      return _db.into(_db.favoriteItems).insert(
        FavoriteItemsCompanion.insert(
          favoriteListId: favoriteListId,
          productId: Value(productId),
          productName: productName,
          price: price,
          imageUrl: Value(imageUrl),
          category: Value(category),
          quantity: Value(qty),
          createdAt: Value(now),
        ),
      );
    }
  }

  @override
  Future<List<FavoriteItem>> getItemsByList(int favoriteListId) async {
    final rows = await (_db.select(_db.favoriteItems)
          ..where((tbl) => tbl.favoriteListId.equals(favoriteListId)))
        .get();
    return rows.map(_mapDbItemToDomain).toList();
  }

  @override
  Stream<List<FavoriteItem>> watchItemsByList(int favoriteListId) {
    return (_db.select(_db.favoriteItems)
          ..where((tbl) => tbl.favoriteListId.equals(favoriteListId)))
        .watch()
        .map((rows) => rows.map(_mapDbItemToDomain).toList());
  }

  @override
  Future<void> updateItemQuantity(int itemId, int quantity) async {
    final qty = quantity < 1 ? 1 : quantity;
    await (_db.update(_db.favoriteItems)..where((tbl) => tbl.id.equals(itemId))).write(
      FavoriteItemsCompanion(
        quantity: Value(qty),
      ),
    );
  }

  @override
  Future<void> deleteItem(int itemId) async {
    await (_db.delete(_db.favoriteItems)..where((tbl) => tbl.id.equals(itemId))).go();
  }

  @override
  Future<void> clearItemsFromList(int favoriteListId) async {
    await (_db.delete(_db.favoriteItems)..where((tbl) => tbl.favoriteListId.equals(favoriteListId))).go();
  }
}
