import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../cart/providers/cart_provider.dart';
import '../data/product_model.dart';
import '../providers/catalog_providers.dart';
import '../../favorite_lists/providers/favorite_list_repository_provider.dart';
import '../../home/providers/theme_provider.dart';

class CatalogScreen extends ConsumerWidget {
  final int? favoriteListId;
  final String? favoriteListName;

  const CatalogScreen({
    super.key,
    this.favoriteListId,
    this.favoriteListName,
  });

  bool get isSelectionMode => favoriteListId != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final page = ref.watch(catalogPageProvider);
    final totalPages = ref.watch(totalCatalogPagesProvider);
    final productsAsync = ref.watch(pagedProductsProvider);
    final query = ref.watch(searchQueryProvider);
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? colorScheme.surface : Colors.lightBlue.shade100,
        foregroundColor: colorScheme.onSurface,
        title: Text(
          isSelectionMode ? 'Selecionar produtos' : 'Catálogo',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (isSelectionMode)
            TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Finalizar'),
            ),
          IconButton(
            tooltip: isDark ? 'Tema claro' : 'Tema escuro',
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => ref.read(themeProvider.notifier).toggleTheme(),
          ),
          if (!isSelectionMode) ...[
            IconButton(
              tooltip: 'Listas de favoritos',
              icon: const Icon(Icons.favorite_border_outlined),
              onPressed: () => Navigator.pushNamed(context, '/favorite-lists'),
            ),
            IconButton(
              tooltip: 'Carrinho',
              icon: const Icon(Icons.shopping_cart_outlined),
              onPressed: () => Navigator.pushNamed(context, '/cart'),
            ),
          ],
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(72),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: TextEditingController(text: query)
                ..selection = TextSelection.collapsed(offset: query.length),
              decoration: InputDecoration(
                hintText: 'Pesquisar produto...',
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          ref.read(searchQueryProvider.notifier).state = '';
                          ref.read(catalogPageProvider.notifier).state = 1;
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                ref.read(searchQueryProvider.notifier).state = value;
                ref.read(catalogPageProvider.notifier).state = 1;
              },
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (isSelectionMode)
            Container(
              width: double.infinity,
              color: isDark ? colorScheme.surfaceContainerHighest : Colors.lightBlue.shade50,
              padding: const EdgeInsets.all(12),
              child: Text(
                'Selecionando produtos para: ${favoriteListName ?? 'lista'}',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: isDark ? colorScheme.onSurface : Colors.lightBlue.shade900,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: cosmeticCategories.keys.map((category) {
                  final selected = category == selectedCategory;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      selectedColor: isDark ? colorScheme.primaryContainer : Colors.lightBlue.shade100,
                      backgroundColor: isDark ? colorScheme.surfaceContainerHighest : Colors.grey.shade100,
                      onSelected: (_) {
                        ref.read(selectedCategoryProvider.notifier).state = category;
                        ref.read(catalogPageProvider.notifier).state = 1;
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Erro ao carregar produtos: $error',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              ),
              data: (products) {
                if (products.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Nenhum produto encontrado para a busca/filtro atual.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.66,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return _ProductCard(
                      product: product,
                      isSelectionMode: isSelectionMode,
                      onFavoritePressed: () => _addToFavoriteList(context, ref, product),
                      onCartPressed: () {
                        ref.read(cartProvider.notifier).addProduct(product);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${product.title} adicionado ao carrinho.')),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    onPressed: page <= 1
                        ? null
                        : () => ref.read(catalogPageProvider.notifier).state = page - 1,
                    icon: const Icon(Icons.chevron_left),
                    label: const Text('Anterior'),
                  ),
                  Text(
                    'Página $page de $totalPages',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  OutlinedButton.icon(
                    onPressed: page >= totalPages
                        ? null
                        : () => ref.read(catalogPageProvider.notifier).state = page + 1,
                    icon: const Icon(Icons.chevron_right),
                    label: const Text('Próxima'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addToFavoriteList(BuildContext context, WidgetRef ref, Product product) async {
    if (favoriteListId == null) return;

    try {
      await ref.read(favoriteListRepositoryProvider).addItemToList(
            favoriteListId: favoriteListId!,
            productId: product.id,
            productName: product.title,
            price: product.price,
            imageUrl: product.thumbnail,
            category: product.category,
            quantity: 1,
          );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${product.title} adicionado à lista.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao adicionar produto: $error')),
      );
    }
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final bool isSelectionMode;
  final VoidCallback onFavoritePressed;
  final VoidCallback onCartPressed;

  const _ProductCard({
    required this.product,
    required this.isSelectionMode,
    required this.onFavoritePressed,
    required this.onCartPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      color: colorScheme.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: product.thumbnail.isEmpty
                  ? Container(
                      color: isDark ? colorScheme.surfaceContainerHighest : Colors.lightBlue.shade50,
                      child: const Icon(Icons.spa_outlined, size: 48, color: Colors.lightBlue),
                    )
                  : Image.network(
                      product.thumbnail,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: isDark ? colorScheme.surfaceContainerHighest : Colors.lightBlue.shade50,
                        child: const Icon(Icons.spa_outlined, size: 48, color: Colors.lightBlue),
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  'R\$ ${product.price.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: isSelectionMode
                      ? ElevatedButton.icon(
                          onPressed: onFavoritePressed,
                          icon: const Icon(Icons.favorite_outline, size: 18),
                          label: const Text('Favoritar'),
                        )
                      : ElevatedButton.icon(
                          onPressed: onCartPressed,
                          icon: const Icon(Icons.add_shopping_cart, size: 18),
                          label: const Text('Carrinho'),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
