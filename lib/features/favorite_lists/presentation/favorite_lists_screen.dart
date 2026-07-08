import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/favorite_list_models.dart';
import '../providers/favorite_list_repository_provider.dart';
import '../providers/favorite_lists_provider.dart';
import 'favorite_list_detail_screen.dart';

class FavoriteListsScreen extends ConsumerWidget {
  const FavoriteListsScreen({super.key});

  static const _iconTypes = [
    'perfume',
    'batom',
    'hidratante',
    'maquiagem',
    'skincare',
    'cabelo',
  ];

  IconData _getIconData(String iconType) {
    switch (iconType.toLowerCase()) {
      case 'perfume':
        return Icons.opacity_outlined;
      case 'batom':
        return Icons.brush_outlined;
      case 'hidratante':
        return Icons.water_drop_outlined;
      case 'maquiagem':
        return Icons.face_outlined;
      case 'skincare':
        return Icons.spa_outlined;
      case 'cabelo':
        return Icons.content_cut_outlined;
      default:
        return Icons.favorite_border_outlined;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _showListDialog(
    BuildContext context,
    WidgetRef ref, [
    FavoriteList? list,
  ]) async {
    final isEdit = list != null;
    final nameController = TextEditingController(text: list?.name ?? '');
    String selectedIconType = list?.iconType ?? 'skincare';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                isEdit ? 'Editar lista' : 'Nova lista de favoritos',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Colors.lightBlue.shade800,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'Nome da lista',
                        hintText: 'Ex: Skincare da semana',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Ícone/categoria',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _iconTypes.map((type) {
                        final selected = selectedIconType == type;
                        return ChoiceChip(
                          avatar: Icon(
                            _getIconData(type),
                            size: 16,
                            color: selected ? Colors.lightBlue.shade800 : Colors.black54,
                          ),
                          label: Text(type),
                          selected: selected,
                          selectedColor: Colors.lightBlue.shade50,
                          backgroundColor: Colors.grey.shade100,
                          labelStyle: TextStyle(
                            color: selected ? Colors.lightBlue.shade800 : Colors.black87,
                            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (value) {
                            if (value) setState(() => selectedIconType = type);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('O nome da lista não pode ficar vazio.')),
                      );
                      return;
                    }

                    try {
                      final repository = ref.read(favoriteListRepositoryProvider);
                      if (isEdit) {
                        await repository.updateList(
                          list.id,
                          name: name,
                          iconType: selectedIconType,
                        );
                      } else {
                        await repository.createList(name, selectedIconType);
                      }

                      if (!context.mounted) return;
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isEdit ? 'Lista atualizada com sucesso.' : 'Lista criada com sucesso.'),
                        ),
                      );
                    } catch (error) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Erro ao salvar lista: $error')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightBlue.shade300,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    FavoriteList list,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            'Excluir lista?',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: Colors.red.shade800,
            ),
          ),
          content: Text(
            'A lista "${list.name}" e todos os produtos dela serão apagados.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
              ),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await ref.read(favoriteListRepositoryProvider).deleteList(list.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lista excluída com sucesso.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao excluir lista: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listsAsync = ref.watch(favoriteListsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Minhas listas de favoritos',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.lightBlue.shade100,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            tooltip: 'Criar lista',
            onPressed: () => _showListDialog(context, ref),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: listsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                const SizedBox(height: 12),
                Text(
                  'Erro ao carregar listas: $error',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(color: Colors.red, fontSize: 15),
                ),
              ],
            ),
          ),
        ),
        data: (lists) {
          if (lists.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.favorite_border, size: 80, color: Colors.lightBlue.shade200),
                    const SizedBox(height: 16),
                    Text(
                      'Nenhuma lista de favoritos criada ainda.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Crie uma lista para salvar produtos do catálogo.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => _showListDialog(context, ref),
                      icon: const Icon(Icons.add),
                      label: const Text('Criar primeira lista'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: lists.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final list = lists[index];
              return Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Colors.lightBlue.shade50),
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.lightBlue.shade50,
                    child: Icon(_getIconData(list.iconType), color: Colors.lightBlue.shade700),
                  ),
                  title: Text(
                    list.name,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'Categoria: ${list.iconType} • Atualizada em ${_formatDate(list.updatedAt)}',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FavoriteListDetailScreen(
                          listId: list.id,
                          listName: list.name,
                          iconType: list.iconType,
                        ),
                      ),
                    );
                  },
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent),
                        tooltip: 'Editar lista',
                        onPressed: () => _showListDialog(context, ref, list),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        tooltip: 'Excluir lista',
                        onPressed: () => _confirmDelete(context, ref, list),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showListDialog(context, ref),
        backgroundColor: Colors.lightBlue.shade300,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(
          'Nova lista',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
