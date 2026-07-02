import 'package:app_de_produtos/features/cart/presentation/cart_screen.dart';
import 'package:app_de_produtos/features/cart/providers/cart_provider.dart';
import 'package:app_de_produtos/features/home/providers/theme_provider.dart';
import 'package:app_de_produtos/features/shopping_list/presentation/shopping_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/product_model.dart';
import '../providers/catalog_providers.dart';

class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final page = ref.watch(catalogPageProvider);
    final totalPages = ref.watch(totalCatalogPagesProvider);
    final productsAsync = ref.watch(pagedProductsProvider);
    final filteredAsync = ref.watch(filteredProductsProvider);
    final cartCount = ref.watch(cartItemsCountProvider);
    final themeNotifier = ref.watch(themeProvider.notifier);
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Catálogo',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Tema claro' : 'Tema escuro',
            onPressed: themeNotifier.toggleTheme,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          IconButton(
            tooltip: 'Minhas listas',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ShoppingListScreen()),
              );
            },
            icon: const Icon(Icons.playlist_add_check_outlined),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: 'Carrinho',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
                icon: const Icon(Icons.shopping_cart_outlined),
              ),
              if (cartCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 9,
                    child: Text('$cartCount', style: const TextStyle(fontSize: 11)),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _SearchBar(),
          _CategoryFilters(selectedCategory: selectedCategory),
          Expanded(
            child: productsAsync.when(
              data: (products) {
                final totalProducts = filteredAsync.maybeWhen(
                  data: (items) => items.length,
                  orElse: () => 0,
                );

                if (products.isEmpty) {
                  return _EmptyCatalog(totalProducts: totalProducts);
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.58,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    return _ProductCard(product: products[index]);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => _ErrorState(
                message: 'Erro ao carregar catálogo: $err',
                onRetry: () => ref.invalidate(productsProvider(selectedCategory)),
              ),
            ),
          ),
          _PaginationBar(currentPage: page, totalPages: totalPages),
        ],
      ),
    );
  }
}

class _SearchBar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: TextField(
        onChanged: (value) {
          ref.read(searchQueryProvider.notifier).state = value;
          ref.read(catalogPageProvider.notifier).state = 1;
        },
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Pesquisar produto pelo nome...',
        ),
      ),
    );
  }
}

class _CategoryFilters extends ConsumerWidget {
  final String selectedCategory;

  const _CategoryFilters({required this.selectedCategory});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 54,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: cosmeticCategories.keys.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final label = cosmeticCategories.keys.elementAt(index);
          return ChoiceChip(
            label: Text(label),
            selected: label == selectedCategory,
            onSelected: (_) {
              ref.read(selectedCategoryProvider.notifier).state = label;
              ref.read(catalogPageProvider.notifier).state = 1;
            },
          );
        },
      ),
    );
  }
}

class _ProductCard extends ConsumerWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Image.network(
              product.thumbnail,
              fit: BoxFit.cover,
              width: double.infinity,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(child: CircularProgressIndicator(strokeWidth: 2));
              },
              errorBuilder: (context, error, stackTrace) => Container(
                color: const Color(0xFFE0F2FE),
                alignment: Alignment.center,
                child: const Icon(Icons.spa_outlined, size: 42),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  'R\$ ${product.price.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(cartProvider.notifier).addProduct(product);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${product.title} adicionado ao carrinho.')),
                      );
                    },
                    icon: const Icon(Icons.add_shopping_cart, size: 16),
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

class _PaginationBar extends ConsumerWidget {
  final int currentPage;
  final int totalPages;

  const _PaginationBar({required this.currentPage, required this.totalPages});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final safePage = currentPage.clamp(1, totalPages);
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: const Border(top: BorderSide(color: Color(0xFFE0F2FE))),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: safePage <= 1
                    ? null
                    : () => ref.read(catalogPageProvider.notifier).state = safePage - 1,
                icon: const Icon(Icons.chevron_left),
                label: const Text('Anterior'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '$safePage / $totalPages',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: safePage >= totalPages
                    ? null
                    : () => ref.read(catalogPageProvider.notifier).state = safePage + 1,
                icon: const Icon(Icons.chevron_right),
                label: const Text('Próxima'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  final int totalProducts;

  const _EmptyCatalog({required this.totalProducts});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          totalProducts == 0
              ? 'Nenhum produto encontrado para esse filtro ou pesquisa.'
              : 'Nenhum produto nesta página.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
