// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_lists_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(favoriteLists)
final favoriteListsProvider = FavoriteListsProvider._();

final class FavoriteListsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FavoriteList>>,
          List<FavoriteList>,
          Stream<List<FavoriteList>>
        >
    with
        $FutureModifier<List<FavoriteList>>,
        $StreamProvider<List<FavoriteList>> {
  FavoriteListsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoriteListsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoriteListsHash();

  @$internal
  @override
  $StreamProviderElement<List<FavoriteList>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<FavoriteList>> create(Ref ref) {
    return favoriteLists(ref);
  }
}

String _$favoriteListsHash() => r'935e2b1acb779940bc7865873a3523df1f037525';
