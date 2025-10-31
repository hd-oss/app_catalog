import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/product_repository_impl.dart';
import '../../data/services/api_service.dart';
import '../../data/services/dio_client.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';

// Providers
final dioClientProvider = Provider<DioClient>((ref) => DioClient());

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(dioClient: ref.watch(dioClientProvider));
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepositoryImpl(apiService: ref.watch(apiServiceProvider));
});

final searchQueryProvider = StateProvider<String>((ref) => '');
final loadedCountProvider = StateProvider<int>((ref) => 10);
final productDataProvider = StateProvider<List<ProductEntity>>((ref) => []);
final hasMoreProvider = StateProvider<bool>((ref) => true);

// Products Provider - Fetch all products once
final productsProvider = FutureProvider<List<ProductEntity>>((ref) async {
  if (!ref.read(hasMoreProvider.notifier).state) return ref.read(productDataProvider);
  return ref
      .watch(productRepositoryProvider)
      .getProducts(limit: ref.watch(loadedCountProvider));
});

// Loaded Products Provider - Returns incrementally loaded products
final loadedProductsProvider = FutureProvider<List<ProductEntity>>((ref) async {
  final currentData = ref.watch(productDataProvider);
  final products = await ref.watch(productsProvider.future);

  final existingIds = currentData.map((p) => p.id).toSet();
  final newProducts = products.where((p) => !existingIds.contains(p.id)).toList();

    

  // Add new products only if there are no existing products with the same ID
  if (newProducts.isNotEmpty) {
    currentData.addAll(newProducts);
  }

  return currentData;
});

// Filtered Products Provider based on search (with infinite scroll)
final filteredProductsProvider =
    FutureProvider<List<ProductEntity>>((ref) async {
  final products = await ref.watch(loadedProductsProvider.future);
  final searchQuery = ref.watch(searchQueryProvider);

  if (searchQuery.isEmpty) return products;

  return products
      .where((product) =>
          product.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          product.category.toLowerCase().contains(searchQuery.toLowerCase()))
      .toList();
});

// Single Product Provider
final singleProductProvider =
    FutureProvider.family<ProductEntity, int>((ref, id) async {
  return ref.watch(productRepositoryProvider).getProductById(id);
});

// Categories Provider
final categoriesProvider = FutureProvider<List<String>>((ref) async {
  return ref.watch(productRepositoryProvider).getCategories();
});
