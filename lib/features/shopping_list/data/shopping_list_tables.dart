import 'package:drift/drift.dart';

class ShoppingLists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();
  DateTimeColumn get dataCriacao => dateTime().withDefault(currentDateAndTime)();
}

class ShoppingListItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get listId => integer().references(ShoppingLists, #id)();
  IntColumn get productId => integer().nullable()();
  TextColumn get nomeProduto => text()();
  RealColumn get preco => real().withDefault(const Constant(0))();
  TextColumn get thumbnail => text().nullable()();
  IntColumn get quantidade => integer().withDefault(const Constant(1))();
  BoolColumn get comprado => boolean().withDefault(const Constant(false))();
}
