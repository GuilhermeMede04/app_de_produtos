import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/database/database_provider.dart';
import '../repositories/favorite_list_repository.dart';

part 'favorite_list_repository_provider.g.dart';

@Riverpod(keepAlive: true)
FavoriteListRepository favoriteListRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftFavoriteListRepository(db);
}
