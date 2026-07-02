class LocalShoppingList {
  final int id;
  final String nome;
  final DateTime dataCriacao;

  const LocalShoppingList({
    required this.id,
    required this.nome,
    required this.dataCriacao,
  });
}

class LocalShoppingListItem {
  final int id;
  final int listId;
  final int? productId;
  final String nomeProduto;
  final double preco;
  final String? thumbnail;
  final int quantidade;
  final bool comprado;

  const LocalShoppingListItem({
    required this.id,
    required this.listId,
    required this.productId,
    required this.nomeProduto,
    required this.preco,
    required this.thumbnail,
    required this.quantidade,
    required this.comprado,
  });
}

class ShoppingListItemInput {
  final int listId;
  final int? productId;
  final String nomeProduto;
  final double preco;
  final String? thumbnail;
  final int quantidade;
  final bool comprado;

  const ShoppingListItemInput({
    required this.listId,
    required this.nomeProduto,
    this.productId,
    this.preco = 0,
    this.thumbnail,
    this.quantidade = 1,
    this.comprado = false,
  });
}
