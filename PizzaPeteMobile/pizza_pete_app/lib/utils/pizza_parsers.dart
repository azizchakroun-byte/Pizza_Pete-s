import 'package:dio/dio.dart';

int parseId(dynamic raw) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  return int.tryParse(raw?.toString() ?? '') ?? 0;
}

double catalogPrice(Map<dynamic, dynamic> item) {
  final raw = item['price'] ?? item['unitPrice'] ?? item['basePrice'] ??
      item['amount'] ?? item['prix'];
  if (raw is Map) {
    return parsePrice(raw['amount'] ?? raw['value'] ?? raw['price']);
  }
  return parsePrice(raw);
}

double parsePrice(dynamic raw) {
  if (raw is num) return raw.toDouble();
  final cleaned = (raw?.toString() ?? '0')
      .replaceAll(RegExp(r'[^0-9.,-]'), '')
      .replaceAll(',', '.');
  return double.tryParse(cleaned) ?? 0.0;
}

String catalogImage(Map<dynamic, dynamic> item, [int index = 0]) {
  final name = (item['name'] ?? item['title'] ?? '').toString().toLowerCase().trim();
  const pizzaPhotos = <String, String>{
    'margherita': '/images/pizzas/margherita.jpg',
    'pepperoni': 'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?auto=format&fit=crop&w=1000&q=85',
    '4 fromages': '/images/pizzas/quattro-formaggi.jpg',
    'diavola': '/images/pizzas/diavola.jpg',
    'capricciosa': '/images/pizzas/capricciosa.jpg',
    'prosciutto e rucola': 'https://images.unsplash.com/photo-1664309641932-0e03e0771b97?auto=format&fit=crop&w=1000&q=85',
    'ortolana': 'https://images.unsplash.com/photo-1708075260187-5326f625b320?auto=format&fit=crop&w=1000&q=85',
    'marinara': 'https://images.unsplash.com/photo-1588315029754-2dd089d39a1a?auto=format&fit=crop&w=1000&q=85',
    'burrata': '/images/pizzas/burrata.jpg',
    'tartufo': '/images/pizzas/tartufo.jpg',
  };
  final exact = pizzaPhotos[name];
  if (exact != null) return exact;
  final url = item['imageUrl'] ?? item['image'] ?? item['photoUrl'];
  if (url != null && url.toString().trim().isNotEmpty) return url.toString();
  const fallback = [
    'https://images.unsplash.com/photo-1564936281291-294551497d81?auto=format&fit=crop&w=1000&q=85',
    'https://images.unsplash.com/photo-1664309641932-0e03e0771b97?auto=format&fit=crop&w=1000&q=85',
    'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&w=1000&q=85',
    'https://images.unsplash.com/photo-1708075260187-5326f625b320?auto=format&fit=crop&w=1000&q=85',
  ];
  return fallback[index % fallback.length];
}

String extractDioError(DioException e, String fallback) {
  final data = e.response?.data;
  if (data is Map) {
    final err = data['error'] ?? data['message'] ?? data['detail'];
    if (err != null && err.toString().trim().isNotEmpty) {
      return err.toString();
    }
  } else if (data != null && data.toString().trim().isNotEmpty) {
    return data.toString();
  }
  return e.message ?? fallback;
}
