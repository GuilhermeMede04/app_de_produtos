import 'package:app_de_produtos/features/cart/providers/cart_provider.dart';
import 'package:app_de_produtos/features/shopping_list/presentation/shopping_list_detail_screen.dart';
import 'package:app_de_produtos/features/shopping_list/data/shopping_list_models.dart';
import 'package:app_de_produtos/features/shopping_list/providers/shopping_list_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final total = ref.watch(cartTotalProvider);
    final listsAsync = ref.watch(shoppingListsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Carrinho')),
      body: items.isEmpty
          ? const Center(child: Text('Carrinho vazio. Adicione produtos pelo catálogo.'))
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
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
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Salvar carrinho como nova lista'),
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
                                  ? 'Nenhuma lista existente'
                                  : 'Adicionar a uma lista existente',
                            ),
                          ),
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (err, stack) => Text(
                            'Erro ao carregar listas: $err',
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  void _showCreateListFromCartDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(text: 'Minha lista de compras');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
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
          ),
        ],
      ),
    );
  }

  Future<int> _createListFromCart(WidgetRef ref, String name) async {
    final items = ref.read(cartProvider);
    if (items.isEmpty) {
      throw Exception('Carrinho vazio');
    }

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
    final items = ref.read(cartProvider);
    if (items.isEmpty) return;

    showDialog(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Enviar para qual lista?'),
        children: lists.map((list) {
          return SimpleDialogOption(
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
                ref.read(cartProvider.notifier).clear();
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Carrinho enviado para ${list.nome}.')),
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
}
