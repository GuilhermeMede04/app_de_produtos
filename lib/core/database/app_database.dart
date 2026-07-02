import 'package:drift/drift.dart';
import '../../features/shopping_list/data/shopping_list_tables.dart';
import 'database_executor.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [ShoppingLists, ShoppingListItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(shoppingListItems, shoppingListItems.preco as GeneratedColumn<Object>);
            await m.addColumn(shoppingListItems, shoppingListItems.thumbnail as GeneratedColumn<Object>);
          }
        },
      );
}
