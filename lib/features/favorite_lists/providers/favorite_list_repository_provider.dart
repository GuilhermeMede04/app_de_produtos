import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/favorite_list_repository.dart';

final favoriteListRepositoryProvider = Provider<FavoriteListRepository>(
  (ref) => createFavoriteListRepository(ref),
);