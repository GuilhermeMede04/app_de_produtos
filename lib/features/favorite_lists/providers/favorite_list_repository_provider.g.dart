// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_list_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(favoriteListRepository)
final favoriteListRepositoryProvider = FavoriteListRepositoryProvider._();

final class FavoriteListRepositoryProvider
    extends
        $FunctionalProvider<
          FavoriteListRepository,
          FavoriteListRepository,
          FavoriteListRepository
        >
    with $Provider<FavoriteListRepository> {
  FavoriteListRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoriteListRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoriteListRepositoryHash();

  @$internal
  @override
  $ProviderElement<FavoriteListRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FavoriteListRepository create(Ref ref) {
    return favoriteListRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FavoriteListRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FavoriteListRepository>(value),
    );
  }
}

String _$favoriteListRepositoryHash() =>
    r'e9e2ece8bd1c5d2025d4fb35cfd2a3ac268951fa';
