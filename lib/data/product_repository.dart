import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductException implements Exception {
  final String message;
  const ProductException(this.message);

  @override
  String toString() => message;
}

class ProductRepository {
  ProductRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  // Base endpoint: https://dummyjson.com/products
  // The API returns 30 items by default; limit=100 loads more for search.
  static final Uri _productsUri =
      Uri.parse('https://dummyjson.com/products?limit=100');

  Future<List<Product>> fetchProducts() async {
    try {
      final response =
          await _client.get(_productsUri).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw ProductException(
            'Server error (${response.statusCode}). Please try again.');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final list = data['products'] as List? ?? const [];
      return list
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ProductException {
      rethrow;
    } on TimeoutException {
      throw const ProductException(
          'The request timed out. Check your connection and try again.');
    } catch (_) {
      throw const ProductException(
          "Couldn't load products. Check your connection and try again.");
    }
  }
}
