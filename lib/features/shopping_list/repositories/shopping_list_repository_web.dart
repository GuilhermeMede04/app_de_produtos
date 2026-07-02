import 'dart:convert';
import 'dart:html' as html;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/shopping_list_models.dart';
import 'shopping_list_repository_base.dart';

ShoppingListRepository createShoppingListRepository(Ref ref) {
  return WebShoppingListRepository();
}

class WebShoppingListRepository implements ShoppingListRepository {
  static const _listsKey = 'app_de_produtos.shopping_lists';
  static const _itemsKey = 'app_de_produtos.shopping_list_items';
  static const _listIdKey = 'app_de_produtos.next_list_id';
  static const _itemIdKey = 'app_de_produtos.next_item_id';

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

  @override
  Future<List<LocalShoppingList>> getLists() async {
    return _readMapList(_listsKey)
        .map((item) => LocalShoppingList(
              id: item['id'] as int,
              nome: item['nome'] as String,
              dataCriacao: DateTime.tryParse(item['dataCriacao'] as String? ?? '') ?? DateTime.now(),
            ))
        .toList()
      ..sort((a, b) => b.dataCriacao.compareTo(a.dataCriacao));
  }

  @override
  Future<List<LocalShoppingListItem>> getItems(int listId) async {
    return _readMapList(_itemsKey)
        .where((item) => item['listId'] == listId)
        .map((item) => LocalShoppingListItem(
              id: item['id'] as int,
              listId: item['listId'] as int,
              productId: item['productId'] as int?,
              nomeProduto: item['nomeProduto'] as String,
              preco: (item['preco'] as num?)?.toDouble() ?? 0,
              thumbnail: item['thumbnail'] as String?,
              quantidade: item['quantidade'] as int? ?? 1,
              comprado: item['comprado'] as bool? ?? false,
            ))
        .toList();
  }

  @override
  Future<int> createList(String nome) async {
    final lists = _readMapList(_listsKey);
    final id = _nextId(_listIdKey);
    lists.add({
      'id': id,
      'nome': nome,
      'dataCriacao': DateTime.now().toIso8601String(),
    });
    _writeMapList(_listsKey, lists);
    return id;
  }

  @override
  Future<void> updateListName(int id, String nome) async {
    final lists = _readMapList(_listsKey);
    final index = lists.indexWhere((item) => item['id'] == id);
    if (index == -1) throw Exception('Lista não encontrada.');
    lists[index]['nome'] = nome;
    _writeMapList(_listsKey, lists);
  }

  @override
  Future<void> deleteList(int id) async {
    final lists = _readMapList(_listsKey)..removeWhere((item) => item['id'] == id);
    final items = _readMapList(_itemsKey)..removeWhere((item) => item['listId'] == id);
    _writeMapList(_listsKey, lists);
    _writeMapList(_itemsKey, items);
  }

  @override
  Future<int> addItem(ShoppingListItemInput input) async {
    final items = _readMapList(_itemsKey);
    final id = _nextId(_itemIdKey);
    items.add({
      'id': id,
      'listId': input.listId,
      'productId': input.productId,
      'nomeProduto': input.nomeProduto,
      'preco': input.preco < 0 ? 0 : input.preco,
      'thumbnail': input.thumbnail,
      'quantidade': input.quantidade < 1 ? 1 : input.quantidade,
      'comprado': input.comprado,
    });
    _writeMapList(_itemsKey, items);
    return id;
  }

  @override
  Future<void> updateItem(LocalShoppingListItem item) async {
    final items = _readMapList(_itemsKey);
    final index = items.indexWhere((row) => row['id'] == item.id);
    if (index == -1) throw Exception('Item não encontrado.');
    items[index] = {
      'id': item.id,
      'listId': item.listId,
      'productId': item.productId,
      'nomeProduto': item.nomeProduto,
      'preco': item.preco < 0 ? 0 : item.preco,
      'thumbnail': item.thumbnail,
      'quantidade': item.quantidade < 1 ? 1 : item.quantidade,
      'comprado': item.comprado,
    };
    _writeMapList(_itemsKey, items);
  }

  @override
  Future<void> deleteItem(int id) async {
    final items = _readMapList(_itemsKey)..removeWhere((item) => item['id'] == id);
    _writeMapList(_itemsKey, items);
  }

  @override
  Future<void> setItemBought(int id, bool comprado) async {
    final items = _readMapList(_itemsKey);
    final index = items.indexWhere((item) => item['id'] == id);
    if (index == -1) throw Exception('Item não encontrado.');
    items[index]['comprado'] = comprado;
    _writeMapList(_itemsKey, items);
  }
}
