import 'package:app_de_produtos/features/cart/providers/cart_provider.dart';
<<<<<<< HEAD
import 'package:app_de_produtos/features/shopping_list/presentation/shopping_list_detail_screen.dart';
import 'package:app_de_produtos/features/shopping_list/data/shopping_list_models.dart';
import 'package:app_de_produtos/features/shopping_list/providers/shopping_list_providers.dart';
=======
import 'package:app_de_produtos/features/favorite_lists/data/favorite_list_models.dart';
import 'package:app_de_produtos/features/favorite_lists/presentation/favorite_list_detail_screen.dart';
import 'package:app_de_produtos/features/favorite_lists/providers/favorite_list_items_provider.dart';
import 'package:app_de_produtos/features/favorite_lists/providers/favorite_list_repository_provider.dart';
import 'package:app_de_produtos/features/favorite_lists/providers/favorite_lists_provider.dart';
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
<<<<<<< HEAD
    final listsAsync = ref.watch(shoppingListsProvider);
=======
    final listsAsync = ref.watch(favoriteListsProvider);
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)

    return Scaffold(
      appBar: AppBar(title: const Text('Carrinho')),
      body: items.isEmpty
<<<<<<< HEAD
          ? const Center(child: Text('Carrinho vazio. Adicione produtos pelo catálogo.'))
=======
          ? _EmptyCart(listsAsync: listsAsync)
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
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
                              onPressed: () => ref
                                  .read(cartProvider.notifier)
                                  .decrementProduct(item.product.id),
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
<<<<<<< HEAD
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Salvar carrinho como nova lista'),
=======
                          icon: const Icon(Icons.favorite_outline),
                          label: const Text('Salvar carrinho como lista de favoritos'),
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
                        ),
                        const SizedBox(height: 8),
                        listsAsync.when(
                          data: (lists) => OutlinedButton.icon(
                            onPressed: lists.isEmpty
                                ? null
                                : () => _showSendToListDialog(context, ref, lists),
                            icon: const Icon(Icons.playlist_add_check),
                            label: Text(
                              lists.isEmpty
<<<<<<< HEAD
                                  ? 'Nenhuma lista existente'
                                  : 'Adicionar a uma lista existente',
=======
                                  ? 'Nenhuma lista de favoritos existente'
                                  : 'Adicionar a uma lista de favoritos',
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
                            ),
                          ),
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (err, stack) => Text(
                            'Erro ao carregar listas: $err',
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                          ),
                        ),
<<<<<<< HEAD
=======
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
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

<<<<<<< HEAD
  void _showCreateListFromCartDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(text: 'Minha lista de compras');
=======
  void _finishPurchase(BuildContext context, WidgetRef ref) {
    final total = ref.read(cartTotalProvider);
    if (ref.read(cartProvider).isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('O carrinho está vazio.')),
      );
      return;
    }
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
<<<<<<< HEAD
        title: const Text('Salvar carrinho'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nome da lista'),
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
                final listId = await _createListFromCart(ref, name);
                ref.read(cartProvider.notifier).clear();
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Lista criada com sucesso.')),
                );
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ShoppingListDetailScreen(listId: listId, listName: name),
                  ),
                );
              } catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Erro ao salvar lista: $error')),
                );
              }
            },
            child: const Text('Salvar'),
=======
        title: const Text('Compra finalizada'),
        content: Text('Compra finalizada com sucesso!\nTotal: R\$ ${total.toStringAsFixed(2)}'),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(cartProvider.notifier).clear();
              Navigator.pop(context);
            },
            child: const Text('OK'),
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
          ),
        ],
      ),
    );
  }

<<<<<<< HEAD
  Future<int> _createListFromCart(WidgetRef ref, String name) async {
=======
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
                items: iconTypes
                    .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                    .toList(),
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
                  final listId = await _createListFromCart(ref, name, iconType);
                  ref.read(cartProvider.notifier).clear();
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Lista de favoritos criada com sucesso.')),
                  );
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FavoriteListDetailScreen(
                        listId: listId,
                        listName: name,
                        iconType: iconType,
                      ),
                    ),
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

  Future<int> _createListFromCart(WidgetRef ref, String name, String iconType) async {
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
    final items = ref.read(cartProvider);
    if (items.isEmpty) {
      throw Exception('Carrinho vazio');
    }

<<<<<<< HEAD
    final repository = ref.read(shoppingListRepositoryProvider);
    final listId = await repository.createList(name);

    for (final item in items) {
      await repository.addItem(
        ShoppingListItemInput(
          listId: listId,
          productId: item.product.id,
          nomeProduto: item.product.title,
          preco: item.product.price,
          thumbnail: item.product.thumbnail,
          quantidade: item.quantity,
        ),
      );
    }

    ref.invalidate(shoppingListsProvider);
    ref.invalidate(listItemsProvider(listId));
    return listId;
  }

  void _showSendToListDialog(BuildContext context, WidgetRef ref, List<LocalShoppingList> lists) {
=======
    final repository = ref.read(favoriteListRepositoryProvider);
    final listId = await repository.createList(name, iconType);

    for (final item in items) {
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

    ref.invalidate(favoriteListsProvider);
    ref.invalidate(favoriteListItemsProvider(listId));
    return listId;
  }

  void _showSendToListDialog(BuildContext context, WidgetRef ref, List<FavoriteList> lists) {
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
    final items = ref.read(cartProvider);
    if (items.isEmpty) return;

    showDialog(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Enviar para qual lista?'),
        children: lists.map((list) {
          return SimpleDialogOption(
<<<<<<< HEAD
            child: Text(list.nome),
            onPressed: () async {
              try {
                final repository = ref.read(shoppingListRepositoryProvider);
                for (final item in items) {
                  await repository.addItem(
                    ShoppingListItemInput(
                      listId: list.id,
                      productId: item.product.id,
                      nomeProduto: item.product.title,
                      preco: item.product.price,
                      thumbnail: item.product.thumbnail,
                      quantidade: item.quantity,
                    ),
                  );
                }
                ref.invalidate(shoppingListsProvider);
                ref.invalidate(listItemsProvider(list.id));
=======
            child: Text(list.name),
            onPressed: () async {
              try {
                final repository = ref.read(favoriteListRepositoryProvider);
                for (final item in items) {
                  await repository.addItemToList(
                    favoriteListId: list.id,
                    productId: item.product.id,
                    productName: item.product.title,
                    price: item.product.price,
                    imageUrl: item.product.thumbnail,
                    category: item.product.category,
                    quantity: item.quantity,
                  );
                }
                ref.invalidate(favoriteListsProvider);
                ref.invalidate(favoriteListItemsProvider(list.id));
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
                ref.read(cartProvider.notifier).clear();
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
<<<<<<< HEAD
                  SnackBar(content: Text('Carrinho enviado para ${list.nome}.')),
=======
                  SnackBar(content: Text('Carrinho enviado para ${list.name}.')),
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
                );
              } catch (error) {
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Erro ao enviar carrinho: $error')),
                );
              }
            },
          );
        }).toList(),
      ),
    );
  }
<<<<<<< HEAD
=======

  void _showImportListDialog(BuildContext context, WidgetRef ref) {
    final listsAsync = ref.read(favoriteListsProvider);
    listsAsync.when(
      data: (lists) {
        if (lists.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Nenhuma lista de favoritos foi criada.')),
          );
          return;
        }

        showDialog(
          context: context,
          builder: (_) => SimpleDialog(
            title: const Text('Selecionar lista'),
            children: lists.map((list) {
              return SimpleDialogOption(
                child: Text(list.name),
                onPressed: () async {
                  try {
                    final items = await ref.read(favoriteListRepositoryProvider).getItemsByList(list.id);
                    ref.read(cartProvider.notifier).addFavoriteItems(items);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Itens de ${list.name} adicionados ao carrinho.')),
                    );
                  } catch (error) {
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erro ao importar lista: $error')),
                    );
                  }
                },
              );
            }).toList(),
          ),
        );
      },
      loading: () => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('As listas ainda estão carregando.')),
      ),
      error: (err, stack) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao carregar listas: $err')),
      ),
    );
  }
}

class _EmptyCart extends ConsumerWidget {
  final AsyncValue<List<FavoriteList>> listsAsync;

  const _EmptyCart({required this.listsAsync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shopping_cart_outlined, size: 72),
            const SizedBox(height: 12),
            const Text('Carrinho vazio. Adicione produtos pelo catálogo.'),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _showImportListDialog(context, ref),
              icon: const Icon(Icons.favorite_outline),
              label: const Text('Selecionar lista de favoritos'),
            ),
          ],
        ),
      ),
    );
  }

  void _showImportListDialog(BuildContext context, WidgetRef ref) {
    listsAsync.when(
      data: (lists) {
        if (lists.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Nenhuma lista de favoritos foi criada.')),
          );
          return;
        }

        showDialog(
          context: context,
          builder: (_) => SimpleDialog(
            title: const Text('Selecionar lista'),
            children: lists.map((list) {
              return SimpleDialogOption(
                child: Text(list.name),
                onPressed: () async {
                  try {
                    final items = await ref.read(favoriteListRepositoryProvider).getItemsByList(list.id);
                    ref.read(cartProvider.notifier).addFavoriteItems(items);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Itens de ${list.name} adicionados ao carrinho.')),
                    );
                  } catch (error) {
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erro ao importar lista: $error')),
                    );
                  }
                },
              );
            }).toList(),
          ),
        );
      },
      loading: () => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('As listas ainda estão carregando.')),
      ),
      error: (err, stack) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao carregar listas: $err')),
      ),
    );
  }
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
}
