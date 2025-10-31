import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/local_storage_service.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/product_entity.dart';

// Local Storage Service Provider
final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

// Cart State Notifier Provider with persistence
final cartProvider =
    StateNotifierProvider<CartNotifier, List<CartItemEntity>>((ref) {
  final storageService = ref.watch(localStorageServiceProvider);
  return CartNotifier(storageService);
});

class CartNotifier extends StateNotifier<List<CartItemEntity>> {
  final LocalStorageService _storageService;

  CartNotifier(this._storageService) : super([]) {
    _loadCart();
  }

  // Load cart from local storage on initialization
  Future<void> _loadCart() async {
    try {
      await _storageService.init();
      final cartData = await _storageService.loadCart();

      // Parse saved cart data
      final cartItems = <CartItemEntity>[];
      for (var item in cartData) {
        final productData = item['product'] as Map<String, dynamic>;
        final product = ProductEntity(
          id: productData['id'] as int,
          title: productData['title'] as String,
          description: productData['description'] as String,
          price: (productData['price'] as num).toDouble(),
          category: productData['category'] as String,
          image: productData['image'] as String,
          rating: (productData['rating'] as num).toDouble(),
          ratingCount: productData['ratingCount'] as int,
        );

        cartItems.add(CartItemEntity(
          product: product,
          quantity: item['quantity'] as int,
        ));
      }

      state = cartItems;
    } catch (e) {
      // Silently fail - just start with empty cart
      state = [];
    }
  }

  // Save cart to local storage
  Future<void> _saveCart() async {
    try {
      final cartData = state
          .map((item) => {
                'product': {
                  'id': item.product.id,
                  'title': item.product.title,
                  'description': item.product.description,
                  'price': item.product.price,
                  'category': item.product.category,
                  'image': item.product.image,
                  'rating': item.product.rating,
                  'ratingCount': item.product.ratingCount,
                },
                'quantity': item.quantity,
              })
          .toList();

      await _storageService.saveCart(cartData);
    } catch (e) {
      // Silently fail - cart data will be lost but app continues
      // In production, this should use a proper logging service
    }
  }

  void addToCart(ProductEntity product) {
    final existingIndex =
        state.indexWhere((item) => item.product.id == product.id);

    if (existingIndex >= 0) {
      final existingItem = state[existingIndex];
      state = [
        ...state.sublist(0, existingIndex),
        existingItem.copyWith(quantity: existingItem.quantity + 1),
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      state = [
        ...state,
        CartItemEntity(product: product, quantity: 1),
      ];
    }

    _saveCart();
  }

  void addToCartWithQuantity(ProductEntity product, int quantity) {
    final existingIndex =
        state.indexWhere((item) => item.product.id == product.id);

    if (existingIndex >= 0) {
      final existingItem = state[existingIndex];
      state = [
        ...state.sublist(0, existingIndex),
        existingItem.copyWith(quantity: existingItem.quantity + quantity),
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      state = [
        ...state,
        CartItemEntity(product: product, quantity: quantity),
      ];
    }

    _saveCart();
  }

  void removeFromCart(int productId) {
    state = state.where((item) => item.product.id != productId).toList();
    _saveCart();
  }

  void updateQuantity(int productId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(productId);
      return;
    }

    final index = state.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      final item = state[index];
      state = [
        ...state.sublist(0, index),
        item.copyWith(quantity: quantity),
        ...state.sublist(index + 1),
      ];
    }

    _saveCart();
  }

  void clearCart() {
    state = [];
    _storageService.clearCart();
  }

  double getTotalPrice() {
    return state.fold<double>(0, (sum, item) => sum + item.subtotal);
  }

  int getTotalItems() {
    return state.fold<int>(0, (sum, item) => sum + item.quantity);
  }
}
