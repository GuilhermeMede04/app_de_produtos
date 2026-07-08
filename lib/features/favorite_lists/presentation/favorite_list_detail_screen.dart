import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../cart/providers/cart_provider.dart';
import '../../catalog/presentation/catalog_screen.dart';
import '../providers/favorite_list_items_provider.dart';
import '../providers/favorite_list_repository_provider.dart';

class FavoriteListDetailScreen extends ConsumerWidget {
  final int listId;
  final String listName;
  final String? iconType;

  const FavoriteListDetailScreen({
    super.key,
    required this.listId,
    required this.listName,
    this.iconType,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(favoriteListItemsProvider(listId));
    final totalAsync = ref.watch(favoriteListTotalProvider(listId));
    final repository = ref.watch(favoriteListRepositoryProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          listName,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.lightBlue.shade100,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            tooltip: 'Adicionar produtos',
            icon: const Icon(Icons.add_shopping_cart_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CatalogScreen(
                    favoriteListId: listId,
                    favoriteListName: listName,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Erro ao carregar itens: $err',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.red, fontSize: 16),
            ),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.lightBlue.shade200),
                    const SizedBox(height: 16),
                    Text(
                      'Nenhum produto nesta lista.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Adicione produtos pelo catálogo.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CatalogScreen(
                              favoriteListId: listId,
                              favoriteListName: listName,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.lightBlue.shade300,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      icon: const Icon(Icons.search),
                      label: Text(
                        'Ir para o Catálogo',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 24),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final subtotal = item.price * item.quantity;

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: item.imageUrl != null
                              ? Image.network(
                                  item.imageUrl!,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 80,
                                    height: 80,
                                    color: Colors.lightBlue.shade50,
                                    child: const Icon(Icons.spa_outlined, color: Colors.lightBlue),
                                  ),
                                )
                              : Container(
                                  width: 80,
                                  height: 80,
                                  color: Colors.lightBlue.shade50,
                                  child: const Icon(Icons.spa_outlined, color: Colors.lightBlue),
                                ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.productName,
                                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Unitário: R\$ ${item.price.toStringAsFixed(2)}',
                                style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54),
                              ),
                              Text(
                                'Subtotal: R\$ ${subtotal.toStringAsFixed(2)}',
                                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.lightBlue.shade700),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: const Icon(Icons.remove_circle_outline, size: 20, color: Colors.black54),
                                    onPressed: () async {
                                      if (item.quantity > 1) {
                                        try {
                                          await repository.updateItemQuantity(item.id, item.quantity - 1);
                                        } catch (e) {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Erro ao atualizar quantidade: $e')),
                                            );
                                          }
                                        }
                                      }
                                    },
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: Text(
                                      '${item.quantity}',
                                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                  ),
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: const Icon(Icons.add_circle_outline, size: 20, color: Colors.black54),
                                    onPressed: () async {
                                      try {
                                        await repository.updateItemQuantity(item.id, item.quantity + 1);
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Erro ao atualizar quantidade: $e')),
                                          );
                                        }
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () async {
                            try {
                              await repository.deleteItem(item.id);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Produto removido da lista.')),
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Erro ao remover produto: $e')),
                                );
                              }
                            }
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total da lista:',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 16),
                          ),
                          Text(
                            'R\$ ${totalAsync.toStringAsFixed(2)}',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.lightBlue.shade800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          ref.read(cartProvider.notifier).addFavoriteItems(items);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Todos os itens foram adicionados ao carrinho!')),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.lightBlue.shade300,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.shopping_cart),
                        label: Text(
                          'Enviar lista para o carrinho',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
