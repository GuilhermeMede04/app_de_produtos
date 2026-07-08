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

