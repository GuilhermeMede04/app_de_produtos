import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/favorite_list_models.dart';
import 'favorite_list_repository_provider.dart';

part 'favorite_lists_provider.g.dart';

@riverpod
Stream<List<FavoriteList>> favoriteLists(Ref ref) {
  final repository = ref.watch(favoriteListRepositoryProvider);
  return repository.watchLists();
}
