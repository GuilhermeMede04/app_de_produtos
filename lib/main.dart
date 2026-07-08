import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_de_produtos/core/theme/app_theme.dart';
import 'package:app_de_produtos/features/home/presentation/home_screen.dart';
import 'package:app_de_produtos/features/home/providers/theme_provider.dart';
import 'package:app_de_produtos/features/catalog/presentation/catalog_screen.dart';
import 'package:app_de_produtos/features/cart/presentation/cart_screen.dart';
import 'package:app_de_produtos/features/shopping_list/presentation/shopping_list_screen.dart';
<<<<<<< HEAD
void main() {
  runApp(

=======
import 'package:app_de_produtos/features/favorite_lists/presentation/favorite_lists_screen.dart';

void main() {
  runApp(
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
<<<<<<< HEAD

=======
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Veloura',
      debugShowCheckedModeBanner: false,
<<<<<<< HEAD

      theme: AppTheme.light,

      darkTheme: AppTheme.dark,

      themeMode: themeMode,

      initialRoute: '/',
      routes: {
      '/': (context) => const HomeScreen(),
      '/catalog': (context) => const CatalogScreen(),
      '/cart': (context) => const CartScreen(),
      '/shopping-lists': (context) => const ShoppingListScreen(),
=======
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/catalog': (context) => const CatalogScreen(),
        '/cart': (context) => const CartScreen(),
        '/shopping-lists': (context) => const ShoppingListScreen(),
        '/favorite-lists': (context) => const FavoriteListsScreen(),
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
      },
    );
  }
}