import 'package:flutter/material.dart';
import '../utils/app_locale.dart';
import '../utils/pizza_parsers.dart';
import '../services/pizza_api_service.dart';

class CartTab extends StatelessWidget {
  const CartTab({super.key, required this.cart, required this.catalog, required this.total, required this.placingOrder, required this.onAdd, required this.onDecrement, required this.onCheckout, this.onEdit});
  final Map<int, int> cart;
  final List<Map<String, dynamic>> catalog;
  final double total;
  final bool placingOrder;
  final void Function(int) onAdd, onDecrement;
  final VoidCallback onCheckout;
  final ValueChanged<int>? onEdit;

  @override
  Widget build(BuildContext context) {
    if (cart.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.shopping_bag_outlined, size: 64, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 12), Text(PizzaPeteLocale.text('Your cart is empty'), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6), Text(PizzaPeteLocale.text('Add a favourite from the menu to get started.')),
      ]));
    }
    final entries = cart.entries.toList();
    return Column(children: [
      Expanded(child: LayoutBuilder(builder: (context, box) {
        final wide = box.maxWidth > 700;
        return ListView.separated(padding: const EdgeInsets.all(16), itemCount: entries.length, separatorBuilder: (_, __) => const SizedBox(height: 14), itemBuilder: (context, index) {
          final entry = entries[index];
          final pizza = catalog.firstWhere((p) => parseId(p['id'] ?? p['catalogId']) == entry.key, orElse: () => {});
          final name = (pizza['name'] ?? pizza['title'] ?? 'Item #${entry.key}').toString();
          final description = (pizza['description'] ?? pizza['garnitures'] ?? pizza['ingredients'] ?? 'Freshly prepared with Italian ingredients').toString();
          final unit = catalogPrice(pizza);
          final photo = PizzaApiService.resolveImageUrl(catalogImage(pizza, index));
          final details = _CartInfo(name: name, description: description, unit: unit, quantity: entry.value, id: entry.key, onAdd: onAdd, onDecrement: onDecrement, onEdit: entry.key < 0 ? onEdit : null);
          return Card(clipBehavior: Clip.antiAlias, child: wide ? Row(children: [SizedBox(width: 190, height: 180, child: _CartPhoto(url: photo)), Expanded(child: details)]) : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [SizedBox(height: 190, child: _CartPhoto(url: photo)), details]));
        });
      })),
      SafeArea(top: false, child: Container(width: double.infinity, padding: const EdgeInsets.fromLTRB(20, 14, 20, 18), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant))), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(PizzaPeteLocale.text('Order total')), Text(PizzaPeteLocale.price(total), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.primary))]),
        const SizedBox(height: 10), SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: placingOrder ? null : onCheckout, icon: placingOrder ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.shopping_bag_outlined), label: Text(placingOrder ? PizzaPeteLocale.text('Placing order…') : PizzaPeteLocale.text('Place order')))),
      ]))),
    ]);
  }
}

class _CartInfo extends StatelessWidget {
  const _CartInfo({required this.name, required this.description, required this.unit, required this.quantity, required this.id, required this.onAdd, required this.onDecrement, this.onEdit});
  final String name, description;
  final double unit;
  final int quantity, id;
  final void Function(int) onAdd, onDecrement;
  final ValueChanged<int>? onEdit;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)), const SizedBox(height: 5), Text(description, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium), const SizedBox(height: 12),
    Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 16, runSpacing: 10, children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${PizzaPeteLocale.price(unit)} each'), Text('Line total ${PizzaPeteLocale.price(unit * quantity)}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary))]),
      Container(decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(24)), child: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(tooltip: 'Remove one', onPressed: () => onDecrement(id), icon: const Icon(Icons.remove_circle_outline)), Text('$quantity', style: const TextStyle(fontWeight: FontWeight.bold)), IconButton(tooltip: 'Add one', onPressed: () => onAdd(id), icon: const Icon(Icons.add_circle_outline))])),
      if (onEdit != null) OutlinedButton.icon(onPressed: () => onEdit!(id), icon: const Icon(Icons.edit_outlined, size: 17), label: const Text('Edit')),
    ]),
  ]));
}

class _CartPhoto extends StatelessWidget {
  const _CartPhoto({required this.url});
  final String url;
  @override
  Widget build(BuildContext context) => Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFF242424), child: const Center(child: Icon(Icons.local_pizza, size: 64, color: Color(0xFFFF8A00)))));
}
