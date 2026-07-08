import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../favorite_lists/data/favorite_list_models.dart';
import '../../favorite_lists/providers/favorite_list_items_provider.dart';
import '../../favorite_lists/providers/favorite_list_repository_provider.dart';
import '../../favorite_lists/providers/favorite_lists_provider.dart';
import '../providers/cart_provider.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final listsAsync = ref.watch(favoriteListsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrinho'),
      ),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shopping_cart_outlined, size: 64),
                    const SizedBox(height: 12),
                    const Text(
                      'Seu carrinho está vazio.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Adicione produtos pelo catálogo ou importe uma lista de favoritos.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: () => _showImportListDialog(context, ref),
                      icon: const Icon(Icons.playlist_add_check),
                      label: const Text('Selecionar lista de favoritos'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return ListTile(
                        title: Text(item.product.title),
                        subtitle: Text(
                          'Unitário: R\$ ${item.product.price.toStringAsFixed(2)} • Subtotal: R\$ ${item.subtotal.toStringAsFixed(2)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Diminuir',
                              onPressed: () => ref.read(cartProvider.notifier).decrementProduct(item.product.id),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text('${item.quantity}'),
                            IconButton(
                              tooltip: 'Aumentar',
                              onPressed: () => ref.read(cartProvider.notifier).addProduct(item.product),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                            IconButton(
                              tooltip: 'Excluir',
                              onPressed: () {
                                ref.read(cartProvider.notifier).removeProduct(item.product.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('${item.product.title} removido do carrinho.')),
                                );
                              },
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Total: R\$ ${total.toStringAsFixed(2)}',
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => _showCreateListFromCartDialog(context, ref),
                          icon: const Icon(Icons.favorite_outline),
                          label: const Text('Salvar carrinho como lista de favoritos'),
                        ),
                        const SizedBox(height: 8),
                        listsAsync.when(
                          data: (lists) => OutlinedButton.icon(
                            onPressed: lists.isEmpty ? null : () => _showSendToListDialog(context, ref, lists),
                            icon: const Icon(Icons.playlist_add_check),
                            label: Text(
                              lists.isEmpty
                                  ? 'Nenhuma lista de favoritos existente'
                                  : 'Adicionar a uma lista de favoritos',
                            ),
                          ),
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (err, stack) => Text(
                            'Erro ao carregar listas: $err',
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => _showImportListDialog(context, ref),
                          icon: const Icon(Icons.add_shopping_cart),
                          label: const Text('Selecionar lista para o carrinho'),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: () => _finishPurchase(context, ref),
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Finalizar compra'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  void _finishPurchase(BuildContext context, WidgetRef ref) {
    final total = ref.read(cartTotalProvider);
    if (ref.read(cartProvider).isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('O carrinho está vazio.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Compra finalizada'),
        content: Text('Compra finalizada com sucesso!\nTotal: R\$ ${total.toStringAsFixed(2)}'),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(cartProvider.notifier).clear();
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showCreateListFromCartDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(text: 'Minha lista de favoritos');
    String iconType = 'skincare';
    const iconTypes = ['perfume', 'batom', 'hidratante', 'maquiagem', 'skincare', 'cabelo'];

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Salvar carrinho'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: const InputDecoration(labelText: 'Nome da lista'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: iconType,
                decoration: const InputDecoration(labelText: 'Tipo da lista'),
                items: iconTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => iconType = value);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = controller.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Informe um nome para a lista.')),
                  );
                  return;
                }

                try {
                  final listId = await _createFavoriteListFromCart(ref, name, iconType);
                  ref.read(cartProvider.notifier).clear();
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Lista criada com sucesso. ID: $listId')),
                  );
                } catch (error) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erro ao salvar lista: $error')),
                  );
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<int> _createFavoriteListFromCart(WidgetRef ref, String name, String iconType) async {
    final cartItems = ref.read(cartProvider);
    if (cartItems.isEmpty) throw Exception('Carrinho vazio');

    final repository = ref.read(favoriteListRepositoryProvider);
    final listId = await repository.createList(name, iconType);

    for (final item in cartItems) {
      await repository.addItemToList(
        favoriteListId: listId,
        productId: item.product.id,
        productName: item.product.title,
        price: item.product.price,
        imageUrl: item.product.thumbnail,
        category: item.product.category,
        quantity: item.quantity,
      );
    }

    return listId;
  }

  void _showSendToListDialog(BuildContext context, WidgetRef ref, List<FavoriteList> lists) {
    showDialog(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Adicionar a uma lista'),
        children: [
          for (final list in lists)
            SimpleDialogOption(
              onPressed: () async {
                try {
                  await _sendCartToExistingList(ref, list.id);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Produtos adicionados à lista ${list.name}.')),
                  );
                } catch (error) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erro ao adicionar à lista: $error')),
                  );
                }
              },
              child: Text(list.name),
            ),
        ],
      ),
    );
  }

  Future<void> _sendCartToExistingList(WidgetRef ref, int listId) async {
    final cartItems = ref.read(cartProvider);
    if (cartItems.isEmpty) throw Exception('Carrinho vazio');

    final repository = ref.read(favoriteListRepositoryProvider);
    for (final item in cartItems) {
      await repository.addItemToList(
        favoriteListId: listId,
        productId: item.product.id,
        productName: item.product.title,
        price: item.product.price,
        imageUrl: item.product.thumbnail,
        category: item.product.category,
        quantity: item.quantity,
      );
    }
  }

  void _showImportListDialog(BuildContext context, WidgetRef ref) {
    final listsAsync = ref.read(favoriteListsProvider);

    listsAsync.when(
      loading: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Carregando listas, tente novamente.')),
        );
      },
      error: (error, stack) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao carregar listas: $error')),
        );
      },
      data: (lists) {
        if (lists.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Nenhuma lista de favoritos cadastrada.')),
          );
          return;
        }

        showDialog(
          context: context,
          builder: (_) => SimpleDialog(
            title: const Text('Selecionar lista'),
            children: [
              for (final list in lists)
                Consumer(
                  builder: (context, ref, _) {
                    final itemsAsync = ref.watch(favoriteListItemsProvider(list.id));
                    return itemsAsync.maybeWhen(
                      data: (favoriteItems) => SimpleDialogOption(
                        onPressed: favoriteItems.isEmpty
                            ? null
                            : () {
                                ref.read(cartProvider.notifier).addFavoriteItems(favoriteItems);
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Lista ${list.name} adicionada ao carrinho.')),
                                );
                              },
                        child: Text('${list.name} (${favoriteItems.length} itens)'),
                      ),
                      orElse: () => SimpleDialogOption(
                        onPressed: null,
                        child: Text('${list.name} (carregando...)'),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
