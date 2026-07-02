import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/shopping_list_models.dart';
import '../providers/shopping_list_providers.dart';

class ShoppingListDetailScreen extends ConsumerWidget {
  final int listId;
  final String listName;

  const ShoppingListDetailScreen({
    super.key,
    required this.listId,
    required this.listName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(listItemsProvider(listId));

    return Scaffold(
      appBar: AppBar(title: Text(listName)),
      body: itemsAsync.when(
        data: (items) {
          final total = items.fold<double>(
            0,
            (sum, item) => sum + (item.preco * item.quantidade),
          );

          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Lista vazia. Toque em + para adicionar um item manualmente ou salve produtos pelo carrinho.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => ref.invalidate(listItemsProvider(listId)),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final subtotal = item.preco * item.quantidade;
                      return Card(
                        child: ListTile(
                          leading: Checkbox(
                            value: item.comprado,
                            onChanged: (checked) => _toggleBought(context, ref, item.id, checked ?? false),
                          ),
                          title: Text(
                            item.nomeProduto,
                            style: TextStyle(
                              decoration: item.comprado ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          subtitle: Text(
                            'Qtd: ${item.quantidade} • Unitário: R\$ ${item.preco.toStringAsFixed(2)} • Subtotal: R\$ ${subtotal.toStringAsFixed(2)}',
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') _showEditItemDialog(context, ref, item);
                              if (value == 'delete') _deleteItem(context, ref, item);
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Editar')),
                              PopupMenuItem(value: 'delete', child: Text('Excluir')),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    border: const Border(top: BorderSide(color: Color(0xFFE0F2FE))),
                  ),
                  child: Text(
                    'Total da lista: R\$ ${total.toStringAsFixed(2)}',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => _DetailErrorState(
          message: 'Erro ao carregar itens: $err',
          onRetry: () => ref.invalidate(listItemsProvider(listId)),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddItemDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Item'),
      ),
    );
  }

  Future<void> _toggleBought(BuildContext context, WidgetRef ref, int itemId, bool comprado) async {
    try {
      await ref.read(shoppingListRepositoryProvider).setItemBought(itemId, comprado);
      ref.invalidate(listItemsProvider(listId));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao atualizar item: $error')),
      );
    }
  }

  Future<void> _deleteItem(BuildContext context, WidgetRef ref, LocalShoppingListItem item) async {
    try {
      await ref.read(shoppingListRepositoryProvider).deleteItem(item.id);
      ref.invalidate(listItemsProvider(listId));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item removido da lista.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao excluir item: $error')),
      );
    }
  }

  void _showAddItemDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final priceController = TextEditingController(text: '0');
    final qtyController = TextEditingController(text: '1');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Adicionar Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nome do produto')),
            const SizedBox(height: 8),
            TextField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Preço unitário'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantidade'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final qty = int.tryParse(qtyController.text) ?? 1;
              final price = double.tryParse(priceController.text.replaceAll(',', '.')) ?? 0;
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Digite o nome do produto.')));
                return;
              }
              try {
                await ref.read(shoppingListRepositoryProvider).addItem(
                      ShoppingListItemInput(
                        listId: listId,
                        nomeProduto: name,
                        preco: price < 0 ? 0 : price,
                        quantidade: qty < 1 ? 1 : qty,
                      ),
                    );
                ref.invalidate(listItemsProvider(listId));
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Item adicionado.')));
              } catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao adicionar item: $error')));
              }
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  void _showEditItemDialog(BuildContext context, WidgetRef ref, LocalShoppingListItem item) {
    final nameController = TextEditingController(text: item.nomeProduto);
    final priceController = TextEditingController(text: item.preco.toStringAsFixed(2));
    final qtyController = TextEditingController(text: item.quantidade.toString());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Editar Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nome do produto')),
            const SizedBox(height: 8),
            TextField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Preço unitário'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantidade'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final qty = int.tryParse(qtyController.text) ?? item.quantidade;
              final price = double.tryParse(priceController.text.replaceAll(',', '.')) ?? item.preco;
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('O nome do produto não pode ficar vazio.')));
                return;
              }
              try {
                await ref.read(shoppingListRepositoryProvider).updateItem(
                      LocalShoppingListItem(
                        id: item.id,
                        listId: item.listId,
                        productId: item.productId,
                        nomeProduto: name,
                        preco: price < 0 ? 0 : price,
                        thumbnail: item.thumbnail,
                        quantidade: qty < 1 ? 1 : qty,
                        comprado: item.comprado,
                      ),
                    );
                ref.invalidate(listItemsProvider(listId));
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Item atualizado.')));
              } catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao editar item: $error')));
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}

class _DetailErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _DetailErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 42),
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
