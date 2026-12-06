import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

class PizzaApiService {
  static const String _configuredBaseUrl =
      String.fromEnvironment('PIZZA_API_BASE_URL');
  static final PizzaApiService _instance = PizzaApiService._internal();
  factory PizzaApiService() => _instance;

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  late final Dio dio;

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;
    if (kIsWeb) return 'http://localhost:8080/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/api';
    }
    return 'http://localhost:8080/api';
  }

  static String get serverOrigin => baseUrl.replaceFirst(RegExp(r'/api$'), '');
  static String resolveImageUrl(String value) => value.startsWith('/') ? '$serverOrigin$value' : value;

  PizzaApiService._internal() {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ));

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'pizza_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            await _storage.delete(key: 'pizza_token');
          }
          return handler.next(e);
        },
      ),
    );
  }

  Future<bool> hasToken() async {
    final token = await _storage.read(key: 'pizza_token');
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    await _storage.delete(key: 'pizza_token');
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await dio.post('/auth/login', data: {
      'email': email.trim(),
      'password': password,
    });
    await _storage.write(key: 'pizza_token', value: response.data['token']);
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> signup({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    final response = await dio.post('/auth/signup', data: {
      'fullName': fullName.trim(),
      'email': email.trim(),
      'password': password,
      'phone': phone?.trim(),
      'address': address?.trim(),
    });
    await _storage.write(key: 'pizza_token', value: response.data['token']);
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<dynamic>> getCatalog() async {
    final response = await dio.get('/catalog');
    return response.data as List<dynamic>;
  }

  Future<Set<int>> getFavorites() async {
    final raw = await _storage.read(key: 'pizza_favorites');
    if (raw == null) return <int>{};
    try { return (jsonDecode(raw) as List).map((id) => int.tryParse(id.toString()) ?? 0).where((id) => id > 0).toSet(); }
    catch (_) { return <int>{}; }
  }

  Future<void> saveFavorites(Set<int> favorites) async {
    await _storage.write(key: 'pizza_favorites', value: jsonEncode(favorites.toList()));
  }

  Future<Map<String, dynamic>?> getSavedCart() async {
    final raw = await _storage.read(key: 'pizza_basket');
    if (raw == null) return null;
    try { return Map<String, dynamic>.from(jsonDecode(raw) as Map); }
    catch (_) { return null; }
  }

  Future<void> saveCart(Map<int, int> quantities, Map<int, Map<String, dynamic>> customItems) async {
    await _storage.write(key: 'pizza_basket', value: jsonEncode({
      'quantities': quantities.map((key, value) => MapEntry(key.toString(), value)),
      'customItems': customItems.values.toList(),
    }));
  }

  Future<Map<String, dynamic>> placeOrder(
    List<Map<String, dynamic>> items, {
    required String deliveryAddress,
    required String deliveryPhone,
    String? deliveryInstructions,
  }) async {
    final response = await dio.post('/orders', data: {
      'items': items,
      'deliveryAddress': deliveryAddress,
      'deliveryPhone': deliveryPhone,
      'deliveryInstructions': deliveryInstructions,
    });
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<dynamic>> getMyOrders() async {
    final response = await dio.get('/orders/my-orders');
    return response.data as List<dynamic>;
  }
}
