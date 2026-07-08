import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/favorite_list_models.dart';
import 'favorite_list_repository_base.dart';

FavoriteListRepository createFavoriteListRepository(Ref ref) {
  return WebFavoriteListRepository();
}

class WebFavoriteListRepository implements FavoriteListRepository {
  static const _listsKey = 'app_de_produtos.favorite_lists';
  static const _itemsKey = 'app_de_produtos.favorite_items';
  static const _listIdKey = 'app_de_produtos.next_favorite_list_id';
  static const _itemIdKey = 'app_de_produtos.next_favorite_item_id';

  final StreamController<List<FavoriteList>> _listsController = StreamController<List<FavoriteList>>.broadcast();
  final Map<int, StreamController<List<FavoriteItem>>> _itemsControllers = {};

  WebFavoriteListRepository() {
    _emitLists();
  }

  List<Map<String, dynamic>> _readMapList(String key) {
    final raw = html.window.localStorage[key];
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded.whereType<Map>().map((item) => item.cast<String, dynamic>()).toList();
  }

  void _writeMapList(String key, List<Map<String, dynamic>> value) {
    html.window.localStorage[key] = jsonEncode(value);
  }

  int _nextId(String key) {
    final current = int.tryParse(html.window.localStorage[key] ?? '') ?? 1;
    html.window.localStorage[key] = (current + 1).toString();
    return current;
  }

  DateTime _parseDate(Object? value) {
    return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
  }

  FavoriteList _mapList(Map<String, dynamic> item) {
    final createdAt = _parseDate(item['createdAt']);
    return FavoriteList(
      id: item['id'] as int,
      name: item['name'] as String? ?? 'Lista sem nome',
      iconType: item['iconType'] as String? ?? 'skincare',
      createdAt: createdAt,
      updatedAt: _parseDate(item['updatedAt'] ?? item['createdAt']),
    );
  }

  FavoriteItem _mapItem(Map<String, dynamic> item) {
    return FavoriteItem(
      id: item['id'] as int,
      favoriteListId: item['favoriteListId'] as int,
      productId: item['productId'] as int?,
      productName: item['productName'] as String? ?? 'Produto sem nome',
      price: (item['price'] as num?)?.toDouble() ?? 0,
      imageUrl: item['imageUrl'] as String?,
      category: item['category'] as String?,
      quantity: item['quantity'] as int? ?? 1,
      createdAt: _parseDate(item['createdAt']),
    );
  }

  void _emitLists() {
    if (!_listsController.isClosed) {
      _listsController.add(_readMapList(_listsKey).map(_mapList).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)));
    }
  }

  void _emitItems(int listId) {
    final controller = _itemsControllers[listId];
    if (controller != null && !controller.isClosed) {
      controller.add(_readMapList(_itemsKey).where((item) => item['favoriteListId'] == listId).map(_mapItem).toList());
    }
  }

  @override
  Future<int> createList(String name, String iconType) async {
    final lists = _readMapList(_listsKey);
    final id = _nextId(_listIdKey);
    final now = DateTime.now().toIso8601String();
    lists.add({
      'id': id,
      'name': name,
      'iconType': iconType,
      'createdAt': now,
      'updatedAt': now,
    });
    _writeMapList(_listsKey, lists);
    _emitLists();
    return id;
  }

  @override
  Future<List<FavoriteList>> getLists() async {
    return _readMapList(_listsKey).map(_mapList).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Stream<List<FavoriteList>> watchLists() {
    Future.microtask(_emitLists);
    return _listsController.stream;
  }

  @override
  Future<void> updateList(int id, {String? name, String? iconType}) async {
    final lists = _readMapList(_listsKey);
    final index = lists.indexWhere((item) => item['id'] == id);
    if (index == -1) throw Exception('Lista não encontrada.');
    if (name != null) lists[index]['name'] = name;
    if (iconType != null) lists[index]['iconType'] = iconType;
    lists[index]['updatedAt'] = DateTime.now().toIso8601String();
    _writeMapList(_listsKey, lists);
    _emitLists();
  }

  @override
  Future<void> deleteList(int id) async {
    final lists = _readMapList(_listsKey)..removeWhere((item) => item['id'] == id);
    final items = _readMapList(_itemsKey)..removeWhere((item) => item['favoriteListId'] == id);
    _writeMapList(_listsKey, lists);
    _writeMapList(_itemsKey, items);
    _emitLists();
    _emitItems(id);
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
    final items = _readMapList(_itemsKey);
    final existingIndex = items.indexWhere((item) =>
        item['favoriteListId'] == favoriteListId &&
        (productId != null ? item['productId'] == productId : item['productName'] == productName));

    if (existingIndex != -1) {
      final current = items[existingIndex]['quantity'] as int? ?? 1;
      items[existingIndex]['quantity'] = current + qty;
      _writeMapList(_itemsKey, items);
      _emitItems(favoriteListId);
      _emitLists();
      return items[existingIndex]['id'] as int;
    }

    final id = _nextId(_itemIdKey);
    items.add({
      'id': id,
      'favoriteListId': favoriteListId,
      'productId': productId,
      'productName': productName,
      'price': price < 0 ? 0 : price,
      'imageUrl': imageUrl,
      'category': category,
      'quantity': qty,
      'createdAt': DateTime.now().toIso8601String(),
    });
    _writeMapList(_itemsKey, items);
    _emitItems(favoriteListId);
    _emitLists();
    return id;
  }

  @override
  Future<List<FavoriteItem>> getItemsByList(int favoriteListId) async {
    return _readMapList(_itemsKey).where((item) => item['favoriteListId'] == favoriteListId).map(_mapItem).toList();
  }

  @override
  Stream<List<FavoriteItem>> watchItemsByList(int favoriteListId) {
    final controller = _itemsControllers.putIfAbsent(
      favoriteListId,
      () => StreamController<List<FavoriteItem>>.broadcast(),
    );
    Future.microtask(() => _emitItems(favoriteListId));
    return controller.stream;
  }

  @override
  Future<void> updateItemQuantity(int itemId, int quantity) async {
    final items = _readMapList(_itemsKey);
    final index = items.indexWhere((item) => item['id'] == itemId);
    if (index == -1) throw Exception('Item não encontrado.');
    final listId = items[index]['favoriteListId'] as int;
    items[index]['quantity'] = quantity < 1 ? 1 : quantity;
    _writeMapList(_itemsKey, items);
    _emitItems(listId);
    _emitLists();
  }

  @override
  Future<void> deleteItem(int itemId) async {
    final items = _readMapList(_itemsKey);
    final existing = items.where((item) => item['id'] == itemId).cast<Map<String, dynamic>>().toList();
    final listId = existing.isEmpty ? null : existing.first['favoriteListId'] as int?;
    items.removeWhere((item) => item['id'] == itemId);
    _writeMapList(_itemsKey, items);
    if (listId != null) _emitItems(listId);
    _emitLists();
  }

  @override
  Future<void> clearItemsFromList(int favoriteListId) async {
    final items = _readMapList(_itemsKey)..removeWhere((item) => item['favoriteListId'] == favoriteListId);
    _writeMapList(_itemsKey, items);
    _emitItems(favoriteListId);
    _emitLists();
  }
}
