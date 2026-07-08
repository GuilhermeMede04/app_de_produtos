import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/favorite_list_models.dart';
import '../providers/favorite_list_repository_provider.dart';
import '../providers/favorite_lists_provider.dart';
import 'favorite_list_detail_screen.dart';

class FavoriteListsScreen extends ConsumerWidget {
  const FavoriteListsScreen({super.key});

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

  void _showListDialog(BuildContext context, WidgetRef ref, [FavoriteList? list]) {
    final isEdit = list != null;
    final nameController = TextEditingController(text: list?.name ?? '');
    String selectedIconType = list?.iconType ?? 'skincare';

    final allowedIconTypes = ['perfume', 'batom', 'hidratante', 'maquiagem', 'skincare', 'cabelo'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                isEdit ? 'Editar Lista' : 'Nova Lista de Favoritos',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.lightBlue.shade800),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nome da lista',
                        border: OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.lightBlue),
                        ),
                        hintText: 'Ex: Meus perfumes favoritos',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Selecione o ícone/categoria:',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: allowedIconTypes.map((type) {
                        final isSelected = selectedIconType == type;
                        return ChoiceChip(
                          avatar: Icon(
                            _getIconData(type),
                            size: 16,
                            color: isSelected ? Colors.lightBlue.shade800 : Colors.black54,
                          ),
                          label: Text(type),
                          selected: isSelected,
                          selectedColor: Colors.lightBlue.shade50,
                          backgroundColor: Colors.grey.shade100,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.lightBlue.shade800 : Colors.black87,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                selectedIconType = type;
                              });
                            }
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancelar', style: TextStyle(color: Colors.grey.shade700)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('O nome da lista não pode ser vazio.')),
                      );
                      return;
                    }

                    try {
                      final repo = ref.read(favoriteListRepositoryProvider);
                      if (isEdit) {
                        await repo.updateList(list.id, name: name, iconType: selectedIconType);
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Lista atualizada com sucesso!')),
                          );
                        }
                      } else {
                        await repo.createList(name, selectedIconType);
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Lista criada com sucesso!')),
                          );
                        }
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Erro ao salvar lista: $e')),
                        );
                      }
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

  void _confirmDelete(BuildContext context, WidgetRef ref, FavoriteList list) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            'Excluir Lista?',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.red.shade800),
          ),
          content: Text('Tem certeza que deseja excluir a lista "${list.name}"? Todos os itens dela serão apagados.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar', style: TextStyle(color: Colors.grey.shade700)),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await ref.read(favoriteListRepositoryProvider).deleteList(list.id);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Lista excluída com sucesso!')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erro ao excluir lista: $e')),
                    );
                  }
                }
              },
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
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listsAsync = ref.watch(favoriteListsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Minhas Listas de Favoritos',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.lightBlue.shade100,
        foregroundColor: Colors.black87,
      ),
      body: listsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Erro ao carregar listas: $err',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.red, fontSize: 16),
            ),
          ),
        ),
        data: (lists) {
          if (lists.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.favorite_border, size: 80, color: Colors.lightBlue.shade200),
                    const SizedBox(height: 16),
                    Text(
                      'Nenhuma lista de favoritos criada ainda.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Toque no botão abaixo para criar a sua primeira lista!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: lists.length,
            separatorBuilder: (_, index) => const SizedBox(height: 12),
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
                    style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                  ),
                  subtitle: Text(
                    'Atualizado em: ${_formatDate(list.updatedAt)}',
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
                        tooltip: 'Editar nome/ícone',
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
