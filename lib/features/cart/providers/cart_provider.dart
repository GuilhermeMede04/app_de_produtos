import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/data/product_model.dart';
import '../../favorite_lists/data/favorite_list_models.dart';

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({
    required this.product,
    required this.quantity,
  });

  CartItem copyWith({Product? product, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  double get subtotal => product.price * quantity;
}

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => const [];

  void addProduct(Product product, {int quantity = 1}) {
    final safeQuantity = quantity < 1 ? 1 : quantity;
    final index = state.indexWhere((item) => item.product.id == product.id);

    if (index == -1) {
      state = [...state, CartItem(product: product, quantity: safeQuantity)];
      return;
    }

    state = [
      for (var i = 0; i < state.length; i++)
        if (i == index)
          state[i].copyWith(quantity: state[i].quantity + safeQuantity)
        else
          state[i],
    ];
  }

  void addFavoriteItems(List<FavoriteItem> favoriteItems) {
    for (final item in favoriteItems) {
      final product = Product(
        id: item.productId ?? item.id,
        title: item.productName,
        description: 'Produto importado da lista de favoritos',
        price: item.price,
        thumbnail: item.imageUrl ?? '',
        category: item.category ?? 'favoritos',
      );
      addProduct(product, quantity: item.quantity);
    }
  }

  void decrementProduct(int productId) {
    state = [
      for (final item in state)
        if (item.product.id == productId && item.quantity > 1)
          item.copyWith(quantity: item.quantity - 1)
        else if (item.product.id != productId)
          item,
    ];
  }

  void removeProduct(int productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  void clear() {
    state = const [];
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(
  CartNotifier.new,
);

final cartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold<double>(0, (total, item) => total + item.subtotal);
});

final cartItemsCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold<int>(0, (total, item) => total + item.quantity);
});
