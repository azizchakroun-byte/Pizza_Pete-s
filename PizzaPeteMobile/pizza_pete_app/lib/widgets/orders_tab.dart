import 'package:flutter/material.dart';
import '../utils/pizza_parsers.dart';
import '../utils/app_locale.dart';

class OrdersTab extends StatelessWidget {
  const OrdersTab({
    super.key,
    required this.loading,
    required this.error,
    required this.orders,
    required this.onRetry,
  });

  final bool loading;
  final String? error;
  final List<Map<String, dynamic>> orders;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: onRetry, child: const Text('Réessayer')),
            ],
          ),
        ),
      );
    }
    if (orders.isEmpty) {
      return const Center(child: Text('Aucune commande pour le moment.'));
    }

    return RefreshIndicator(
      onRefresh: () async => onRetry(),
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          final orderId = order['id'] ?? order['orderId'] ?? (index + 1);
          final status = (order['status'] ?? 'EN COURS').toString();
          final total = parsePrice(
            order['totalPrice'] ?? order['totalAmount'] ?? order['total'] ?? 0,
          );
          final rawItems = order['items'];
          final itemsSummary = rawItems is List
              ? rawItems
                    .map((item) {
                      if (item is Map) {
                        final qty = item['quantity'] ?? 1;
                        final itemName = item['pizzaName'] ??
                            item['catalogName'] ??
                            item['name'] ??
                            (item['catalogItem'] is Map ? item['catalogItem']['name'] : null) ??
                            (item['pizza'] is Map ? item['pizza']['name'] : null) ??
                            (item['catalog'] is Map ? item['catalog']['name'] : null) ??
                            'Pizza';
                        final custom = item['customization']?.toString();
                        return '${qty}x $itemName${custom == null || custom.isEmpty ? '' : ' ($custom)'}';
                      }
                      return item.toString();
                    })
                    .join(', ')
              : '';

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text('Commande #$orderId — $status'),
              subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [if(itemsSummary.isNotEmpty)Text(itemsSummary),if((order['deliveryAddress']??'').toString().isNotEmpty)Text('Deliver to: ${order['deliveryAddress']}',maxLines:1,overflow:TextOverflow.ellipsis)]),
              trailing: Text(
                PizzaPeteLocale.price(total),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          );
        },
      ),
    );
  }
}
