import '../entities/product_entity.dart';

abstract class ProductRepository {
  Future<List<ProductEntity>> getProducts({int? limit, String? category});
  Future<ProductEntity> getProductById(int id);
  Future<List<String>> getCategories();
}
