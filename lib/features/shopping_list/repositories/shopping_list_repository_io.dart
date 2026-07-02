import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../data/shopping_list_models.dart';
import 'shopping_list_repository_base.dart';

ShoppingListRepository createShoppingListRepository(Ref ref) {
  return DriftShoppingListRepository(ref.watch(appDatabaseProvider));
}

class DriftShoppingListRepository implements ShoppingListRepository {
  final AppDatabase db;

  DriftShoppingListRepository(this.db);

  @override
  Future<List<LocalShoppingList>> getLists() async {
    final rows = await db.select(db.shoppingLists).get();
    return rows
        .map((row) => LocalShoppingList(
              id: row.id,
              nome: row.nome,
              dataCriacao: row.dataCriacao,
            ))
        .toList();
  }

  @override
  Future<List<LocalShoppingListItem>> getItems(int listId) async {
    final rows = await (db.select(db.shoppingListItems)..where((tbl) => tbl.listId.equals(listId))).get();
    return rows
        .map((row) => LocalShoppingListItem(
              id: row.id,
              listId: row.listId,
              productId: row.productId,
              nomeProduto: row.nomeProduto,
              preco: row.preco,
              thumbnail: row.thumbnail,
              quantidade: row.quantidade,
              comprado: row.comprado,
            ))
        .toList();
  }

  @override
  Future<int> createList(String nome) {
    return db.into(db.shoppingLists).insert(ShoppingListsCompanion.insert(nome: nome));
  }

  @override
  Future<void> updateListName(int id, String nome) async {
    await (db.update(db.shoppingLists)..where((tbl) => tbl.id.equals(id))).write(
      ShoppingListsCompanion(nome: Value(nome)),
    );
  }

  @override
  Future<void> deleteList(int id) async {
    await (db.delete(db.shoppingListItems)..where((tbl) => tbl.listId.equals(id))).go();
    await (db.delete(db.shoppingLists)..where((tbl) => tbl.id.equals(id))).go();
  }

  @override
  Future<int> addItem(ShoppingListItemInput input) {
    return db.into(db.shoppingListItems).insert(
          ShoppingListItemsCompanion.insert(
            listId: input.listId,
            productId: Value(input.productId),
            nomeProduto: input.nomeProduto,
            preco: Value(input.preco),
            thumbnail: Value(input.thumbnail),
            quantidade: Value(input.quantidade < 1 ? 1 : input.quantidade),
            comprado: Value(input.comprado),
          ),
        );
  }

  @override
  Future<void> updateItem(LocalShoppingListItem item) async {
    await (db.update(db.shoppingListItems)..where((tbl) => tbl.id.equals(item.id))).write(
      ShoppingListItemsCompanion(
        nomeProduto: Value(item.nomeProduto),
        preco: Value(item.preco < 0 ? 0 : item.preco),
        quantidade: Value(item.quantidade < 1 ? 1 : item.quantidade),
        comprado: Value(item.comprado),
        thumbnail: Value(item.thumbnail),
        productId: Value(item.productId),
      ),
    );
  }

  @override
  Future<void> deleteItem(int id) async {
    await (db.delete(db.shoppingListItems)..where((tbl) => tbl.id.equals(id))).go();
  }

  @override
  Future<void> setItemBought(int id, bool comprado) async {
    await (db.update(db.shoppingListItems)..where((tbl) => tbl.id.equals(id))).write(
      ShoppingListItemsCompanion(comprado: Value(comprado)),
    );
  }
}
