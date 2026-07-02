import '../data/shopping_list_models.dart';

abstract class ShoppingListRepository {
  Future<List<LocalShoppingList>> getLists();
  Future<List<LocalShoppingListItem>> getItems(int listId);
  Future<int> createList(String nome);
  Future<void> updateListName(int id, String nome);
  Future<void> deleteList(int id);
  Future<int> addItem(ShoppingListItemInput input);
  Future<void> updateItem(LocalShoppingListItem item);
  Future<void> deleteItem(int id);
  Future<void> setItemBought(int id, bool comprado);
}
