import 'package:drift/drift.dart';

@DataClassName('DbFavoriteList')
class FavoriteLists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get iconType => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('DbFavoriteItem')
class FavoriteItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get favoriteListId => integer().references(FavoriteLists, #id, onDelete: KeyAction.cascade)();
  IntColumn get productId => integer().nullable()();
  TextColumn get productName => text()();
  RealColumn get price => real()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get category => text().nullable()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
