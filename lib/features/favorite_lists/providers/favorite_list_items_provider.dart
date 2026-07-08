import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/favorite_list_models.dart';
import 'favorite_list_repository_provider.dart';

final favoriteListItemsProvider = StreamProvider.family<List<FavoriteItem>, int>((ref, favoriteListId) {
  final repository = ref.watch(favoriteListRepositoryProvider);
  return repository.watchItemsByList(favoriteListId);
});

final favoriteListTotalProvider = Provider.family<double, int>((ref, favoriteListId) {
  final itemsAsync = ref.watch(favoriteListItemsProvider(favoriteListId));
  return itemsAsync.maybeWhen(
    data: (items) => items.fold<double>(0, (sum, item) => sum + (item.price * item.quantity)),
    orElse: () => 0.0,
  );
});
