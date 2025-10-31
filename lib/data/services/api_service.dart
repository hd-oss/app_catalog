import 'package:dio/dio.dart';
import '../../core/constants/app_constants.dart';
import '../models/product_model.dart';
import 'dio_client.dart';

/// API Service for FakeStore API
/// Handles all HTTP requests using Dio client with interceptors
class ApiService {
  final DioClient _dioClient;

  ApiService({DioClient? dioClient}) : _dioClient = dioClient ?? DioClient();

  /// Fetch all products or filter by category
  Future<List<ProductModel>> fetchProducts({
    int? limit,
    String? category,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (limit != null) {
        queryParams['limit'] = limit;
      }

      final response = await _dioClient.get(
        AppConstants.productsEndpoint,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final List<dynamic> jsonData = response as List<dynamic>;
      final products = jsonData
          .map((json) => ProductModel.fromJson(json as Map<String, dynamic>))
          .toList();

      // Filter by category if provided
      if (category != null && category.isNotEmpty) {
        return products.where((p) => p.category == category).toList();
      }

      return products;
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Error fetching products: $e');
    }
  }

  /// Fetch a single product by ID
  Future<ProductModel> fetchProductById(int id) async {
    try {
      final response = await _dioClient.get(
        '${AppConstants.productsEndpoint}/$id',
      );

      return ProductModel.fromJson(response as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Error fetching product: $e');
    }
  }

  /// Fetch all available categories
  Future<List<String>> fetchCategories() async {
    try {
      final response = await _dioClient.get(
        AppConstants.categoriesEndpoint,
      );

      final List<dynamic> categories = response as List<dynamic>;
      return categories.cast<String>();
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Error fetching categories: $e');
    }
  }

  /// Handle Dio exceptions and convert to AppException
  Exception _handleDioException(DioException e) {
    if (e.error is AppException) {
      return e.error as AppException;
    }
    return Exception(e.message ?? 'Network error occurred');
  }
}
