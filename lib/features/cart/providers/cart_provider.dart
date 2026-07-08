import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../catalog/data/product_model.dart';
<<<<<<< HEAD
=======
import '../../favorite_lists/data/favorite_list_models.dart';
>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)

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

  void addProduct(Product product) {
    final index = state.indexWhere((item) => item.product.id == product.id);
    if (index == -1) {
      state = [...state, CartItem(product: product, quantity: 1)];
      return;
    }

    state = [
      for (var i = 0; i < state.length; i++)
        if (i == index)
          state[i].copyWith(quantity: state[i].quantity + 1)
        else
          state[i],
    ];
  }

<<<<<<< HEAD
=======
  void addFavoriteItems(List<FavoriteItem> favoriteItems) {
    var newState = List<CartItem>.from(state);
    for (final favItem in favoriteItems) {
      final productId = favItem.productId ?? favItem.id;
      final product = Product(
        id: productId,
        title: favItem.productName,
        description: '',
        price: favItem.price,
        thumbnail: favItem.imageUrl ?? '',
        category: favItem.category ?? '',
      );

      final index = newState.indexWhere((item) => item.product.id == product.id);
      if (index == -1) {
        newState.add(CartItem(product: product, quantity: favItem.quantity));
      } else {
        newState[index] = newState[index].copyWith(
          quantity: newState[index].quantity + favItem.quantity,
        );
      }
    }
    state = newState;
  }

>>>>>>> 90ee9a8 (feat: integra listas favoritas, catálogo e carrinho com CRUD completo)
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
