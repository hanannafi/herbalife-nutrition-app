
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiService {
  // URL Backend Elysia
  static const String baseUrl =
      'http://127.0.0.1:3001/api';

  // Header HTTP
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ==========================================
  // POST: MEMBUAT PESANAN / CHECKOUT
  // ==========================================
  static Future<Map<String, dynamic>> createOrder({
    required String customerName,
    required String phone,
    required String address,
    required String paymentMethod,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      if (items.isEmpty) {
        throw Exception('Keranjang masih kosong');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/orders'),
        headers: headers,
        body: jsonEncode({
          'customer_name': customerName,
          'phone': phone,
          'address': address,
          'payment_method': paymentMethod,
          'items': items,
        }),
      );

      print('STATUS CHECKOUT: ${response.statusCode}');
      print('RESPONS CHECKOUT: ${response.body}');

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map) {
        throw Exception('Format respons server tidak valid');
      }

      final result = Map<String, dynamic>.from(decoded);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result['order_id'] != null) {
        return result;
      }

      throw Exception(
        result['message'] ??
            result['error'] ??
            'Pesanan gagal disimpan',
      );
    } catch (e) {
      print('ERROR CHECKOUT: $e');
      rethrow;
    }
  }

  // ==========================================
  // GET: MENGAMBIL SEMUA PESANAN
  // ==========================================
  static Future<List<Map<String, dynamic>>> getOrders() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/orders'),
        headers: headers,
      );

      print('STATUS ORDERS: ${response.statusCode}');
      print('RESPONS ORDERS: ${response.body}');

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        if (result['status'] != 'success') {
          throw Exception('Gagal mengambil data pesanan');
        }

        final List<dynamic> data = result['data'];

        return data.map((item) {
          return Map<String, dynamic>.from(item);
        }).toList();
      }

      throw Exception(
        'Gagal mengambil pesanan: ${response.body}',
      );
    } catch (e) {
      print('ERROR GET ORDERS: $e');
      rethrow;
    }
  }

  // ==========================================
  // PATCH: UPDATE STATUS PESANAN
  // ==========================================
  static Future<void> updateOrderStatus({
    required int id,
    required String status,
  }) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/orders/$id/status'),
        headers: headers,
        body: jsonEncode({
          'status': status,
        }),
      );

      print('STATUS UPDATE ORDER: ${response.statusCode}');
      print('RESPONS UPDATE ORDER: ${response.body}');

      final result = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          result['status'] == 'success') {
        return;
      }

      throw Exception(
        result['message'] ??
            'Gagal memperbarui status pesanan',
      );
    } catch (e) {
      print('ERROR UPDATE ORDER: $e');
      rethrow;
    }
  }

  // ==========================================
  // GET: MENGAMBIL SEMUA PRODUK
  // ==========================================
  static Future<List<Product>> getProducts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products'),
        headers: headers,
      );

      print('STATUS PRODUCTS: ${response.statusCode}');

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        final List<dynamic> data = result['data'];

        return data.map((item) {
          return Product.fromJson(
            Map<String, dynamic>.from(item),
          );
        }).toList();
      }

      throw Exception(
        'Gagal mengambil produk: ${response.body}',
      );
    } catch (e) {
      print('ERROR GET PRODUCTS: $e');
      rethrow;
    }
  }

  // ==========================================
  // GET: MENGAMBIL DETAIL PRODUK
  // ==========================================
  static Future<Product> getProductById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        final data = result['data'] ?? result;

        return Product.fromJson(
          Map<String, dynamic>.from(data),
        );
      }

      throw Exception(
        'Gagal mengambil detail produk: ${response.body}',
      );
    } catch (e) {
      print('ERROR GET PRODUCT: $e');
      rethrow;
    }
  }

  // ==========================================
  // POST: MENAMBAHKAN PRODUK
  // ==========================================
  static Future<void> createProduct({
    required String name,
    required String category,
    required String description,
    required int price,
    required int stock,
    String? image,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/products'),
        headers: headers,
        body: jsonEncode({
          'name': name,
          'category': category,
          'description': description,
          'price': price,
          'stock': stock,
          'image': image,
        }),
      );

      if (response.statusCode != 200 &&
          response.statusCode != 201) {
        throw Exception(
          'Gagal menambahkan produk: ${response.body}',
        );
      }
    } catch (e) {
      print('ERROR CREATE PRODUCT: $e');
      rethrow;
    }
  }

  // ==========================================
  // PUT: MENGUBAH PRODUK
  // ==========================================
  static Future<void> updateProduct({
    required int id,
    required String name,
    required String category,
    required String description,
    required int price,
    required int stock,
    String? image,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/products/$id'),
        headers: headers,
        body: jsonEncode({
          'name': name,
          'category': category,
          'description': description,
          'price': price,
          'stock': stock,
          'image': image,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Gagal mengubah produk: ${response.body}',
        );
      }
    } catch (e) {
      print('ERROR UPDATE PRODUCT: $e');
      rethrow;
    }
  }

  // ==========================================
  // DELETE: MENGHAPUS PRODUK
  // ==========================================
  static Future<void> deleteProduct(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/products/$id'),
        headers: headers,
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Gagal menghapus produk: ${response.body}',
        );
      }
    } catch (e) {
      print('ERROR DELETE PRODUCT: $e');
      rethrow;
    }
  }
}
