import 'database_service.dart';

/// Local Storage Service using SQLite
/// Handles all cart data persistence
class LocalStorageService {
  final DatabaseService _databaseService = DatabaseService();

  /// Initialize database (called once on app startup)
  Future<void> init() async {
    // Database is automatically initialized on first access
    await _databaseService.database;
  }

  /// Save or update a single cart item
  Future<void> saveCartItem({
    required int productId,
    required String productTitle,
    required String productDescription,
    required double productPrice,
    required String productCategory,
    required String productImage,
    required double productRating,
    required int productRatingCount,
    required int quantity,
  }) async {
    try {
      await _databaseService.insertOrUpdateCartItem({
        'product_id': productId,
        'product_title': productTitle,
        'product_description': productDescription,
        'product_price': productPrice,
        'product_category': productCategory,
        'product_image': productImage,
        'product_rating': productRating,
        'product_rating_count': productRatingCount,
        'quantity': quantity,
      });
    } catch (e) {
      throw Exception('Error saving cart item: $e');
    }
  }

  /// Load all cart items
  Future<List<Map<String, dynamic>>> loadCart() async {
    try {
      final items = await _databaseService.getAllCartItems();

      // Convert SQLite format to expected format
      return items
          .map((item) => {
                'product': {
                  'id': item['product_id'],
                  'title': item['product_title'],
                  'description': item['product_description'],
                  'price': item['product_price'],
                  'category': item['product_category'],
                  'image': item['product_image'],
                  'rating': item['product_rating'],
                  'ratingCount': item['product_rating_count'],
                },
                'quantity': item['quantity'],
              })
          .toList();
    } catch (e) {
      throw Exception('Error loading cart: $e');
    }
  }

  /// Save entire cart (bulk operation)
  Future<void> saveCart(List<Map<String, dynamic>> cartItems) async {
    try {
      // Clear existing cart
      await clearCart();

      // Insert all new items
      for (final item in cartItems) {
        final product = item['product'] as Map<String, dynamic>;
        await saveCartItem(
          productId: product['id'] as int,
          productTitle: product['title'] as String,
          productDescription: product['description'] as String,
          productPrice: (product['price'] as num).toDouble(),
          productCategory: product['category'] as String,
          productImage: product['image'] as String,
          productRating: (product['rating'] as num).toDouble(),
          productRatingCount: product['ratingCount'] as int,
          quantity: item['quantity'] as int,
        );
      }
    } catch (e) {
      throw Exception('Error saving cart: $e');
    }
  }

  /// Delete a specific cart item
  Future<void> deleteCartItem(int productId) async {
    try {
      await _databaseService.deleteCartItem(productId);
    } catch (e) {
      throw Exception('Error deleting cart item: $e');
    }
  }

  /// Update cart item quantity
  Future<void> updateCartItemQuantity(int productId, int quantity) async {
    try {
      await _databaseService.updateCartItemQuantity(productId, quantity);
    } catch (e) {
      throw Exception('Error updating cart item quantity: $e');
    }
  }

  /// Clear all cart items
  Future<void> clearCart() async {
    try {
      await _databaseService.deleteAllCartItems();
    } catch (e) {
      throw Exception('Error clearing cart: $e');
    }
  }

  /// Get total number of items in cart
  Future<int> getCartCount() async {
    try {
      return await _databaseService.getCartCount();
    } catch (e) {
      throw Exception('Error getting cart count: $e');
    }
  }

  /// Get total price of cart
  Future<double> getCartTotalPrice() async {
    try {
      return await _databaseService.getCartTotalPrice();
    } catch (e) {
      throw Exception('Error calculating cart total: $e');
    }
  }
}
