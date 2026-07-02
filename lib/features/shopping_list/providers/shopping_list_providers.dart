import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/shopping_list_models.dart';
import '../repositories/shopping_list_repository.dart';
import '../repositories/shopping_list_repository_base.dart';

final shoppingListRepositoryProvider = Provider<ShoppingListRepository>((ref) {
  return createShoppingListRepository(ref);
});

final shoppingListsProvider = FutureProvider<List<LocalShoppingList>>((ref) async {
  final repository = ref.watch(shoppingListRepositoryProvider);
  return repository.getLists();
});

final listItemsProvider = FutureProvider.family<List<LocalShoppingListItem>, int>((ref, listId) async {
  final repository = ref.watch(shoppingListRepositoryProvider);
  return repository.getItems(listId);
});
