import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../services/api_service.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ApiService apiService;

  ProductRepositoryImpl({required this.apiService});

  @override
  Future<List<ProductEntity>> getProducts({
    int? limit,
    String? category,
  }) async {
    try {
      final models = await apiService.fetchProducts(
        limit: limit,
        category: category,
      );
      return models.map((model) => model.toEntity()).toList();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ProductEntity> getProductById(int id) async {
    try {
      final model = await apiService.fetchProductById(id);
      return model.toEntity();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<String>> getCategories() async {
    try {
      return await apiService.fetchCategories();
    } catch (e) {
      rethrow;
    }
  }
}
