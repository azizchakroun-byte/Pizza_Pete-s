import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/pizza_api_service.dart';
import '../utils/app_locale.dart';
import '../utils/pizza_parsers.dart';
import '../pizza_pete_theme.dart';

class PizzaBuilderPage extends StatefulWidget {
  const PizzaBuilderPage({super.key, required this.pizzas, required this.onAdd, this.initialItem});
  final List<Map<String, dynamic>> pizzas;
  final void Function(Map<String, dynamic> item, double price) onAdd;
  final Map<String, dynamic>? initialItem;
  @override
  State<PizzaBuilderPage> createState() => _PizzaBuilderPageState();
}

class _PizzaBuilderPageState extends State<PizzaBuilderPage> {
  static int _nextOrderNo = 101;
  static const _doughs = <String, double>{'Napoletana': 0, 'Romana Thin': .5, 'Pan / Focaccia': 1};
  static const _sauceOptions = <String, double>{'San Marzano': .3, 'Bianca Cream': .5, 'Basil Pesto': .6};
  static const _cheeseOptions = <String, double>{'Fior di Latte': .45, 'Mozzarella': .45, 'Stracciatella': 1};
  static const _toppingOptions = <String, double>{'Salami Piccante': .65, 'Field Mushrooms': .48, 'Taggiasca Olives': .36, 'Roasted Peppers': .39, 'Red Onion': .24, 'Green Chili': .24, 'Fresh Basil': .21};
  static const _photos = <String, String>{
    'Napoletana': 'https://images.unsplash.com/photo-1579751626657-72bc17010498?auto=format&fit=crop&w=400&q=85',
    'Romana Thin': 'https://images.unsplash.com/photo-1586444248902-2f64eddc13df?auto=format&fit=crop&w=400&q=85',
    'Pan / Focaccia': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=400&q=85',
    'San Marzano': 'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?auto=format&fit=crop&w=400&q=85',
    'Bianca Cream': 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=400&q=85',
    'Basil Pesto': 'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?auto=format&fit=crop&w=400&q=85',
    'Fior di Latte': 'https://images.unsplash.com/photo-1559561853-08451507cbe7?auto=format&fit=crop&w=400&q=85',
    'Mozzarella': 'https://images.unsplash.com/photo-1559561853-08451507cbe7?auto=format&fit=crop&w=400&q=85',
    'Stracciatella': 'https://images.unsplash.com/photo-1452195100486-9cc805987862?auto=format&fit=crop&w=400&q=85',
    'Salami Piccante': 'https://cdn12.picryl.com/photo/2016/12/31/salami-sausage-slice-7acf69-1024.jpg',
    'Field Mushrooms': 'https://images.unsplash.com/photo-1520218413338-9f1f2b052274?auto=format&fit=crop&w=400&q=85',
    'Taggiasca Olives': 'https://images.unsplash.com/photo-1747045142277-52f76d35d327?auto=format&fit=crop&w=400&q=85',
    'Roasted Peppers': 'https://images.unsplash.com/photo-1563565375-f3fdfdbefa83?auto=format&fit=crop&w=400&q=85',
    'Red Onion': 'https://images.unsplash.com/photo-1720847009696-4f8795c36e4d?auto=format&fit=crop&w=400&q=85',
    'Green Chili': 'https://images.unsplash.com/photo-1588252303782-cb80119abd6d?auto=format&fit=crop&w=400&q=85',
    'Fresh Basil': 'https://images.unsplash.com/photo-1683403504056-fd9551b9e666?auto=format&fit=crop&w=400&q=85',
  };

  int _pizzaIndex = 0, _turns = 0, _orderNo = _nextOrderNo;
  String _stage = 'Dough', _dough = 'Napoletana', _fulfillment = 'Pickup';
  final Set<String> _selectedSauces = {'San Marzano'}, _selectedCheeses = {'Fior di Latte'}, _selectedToppings = {};
  bool _baking = false;

  @override
  void initState() {
    super.initState();
    final config = widget.initialItem?['customization'];
    if (config is! Map) return;
    _dough = (config['dough'] ?? _dough).toString();
    final sauceList = config['sauces'] ?? config['sauce'];
    if (sauceList is List) { _selectedSauces..clear()..addAll(sauceList.map((e) => e.toString())); }
    else if (sauceList != null) { _selectedSauces..clear()..add(sauceList.toString()); }
    final cheeseList = config['cheeses'] ?? config['cheese'];
    if (cheeseList is List) { _selectedCheeses..clear()..addAll(cheeseList.map((e) => e.toString())); }
    else if (cheeseList != null) { _selectedCheeses..clear()..add(cheeseList.toString()); }
    final toppingList = config['toppings'];
    if (toppingList is List) _selectedToppings.addAll(toppingList.map((e) => e.toString()));
    _fulfillment = (config['fulfillment'] ?? 'Pickup').toString();
    final baseId = parseId(widget.initialItem?['baseCatalogId'] ?? widget.initialItem?['catalogId']);
    final baseIndex = widget.pizzas.indexWhere((p) => parseId(p['id'] ?? p['catalogId']) == baseId);
    if (baseIndex >= 0) _pizzaIndex = baseIndex;
  }

  Map<String, dynamic> get _config => {'dough': _dough, 'sauces': _selectedSauces.toList(), 'cheeses': _selectedCheeses.toList(), 'toppings': _selectedToppings.toList(), 'fulfillment': _fulfillment};
  double _sum(Map<String, double> prices, Iterable<String> selected) => selected.fold(0, (sum, name) => sum + (prices[name] ?? 0));

  @override
  Widget build(BuildContext context) {
    final base = widget.pizzas.isEmpty ? <String, dynamic>{'id': 1, 'name': 'Margherita', 'prix': 14.0} : widget.pizzas[_pizzaIndex.clamp(0, widget.pizzas.length - 1)];
    final basePrice = catalogPrice(base);
    final total = basePrice + _doughs[_dough]! + _sum(_sauceOptions, _selectedSauces) + _sum(_cheeseOptions, _selectedCheeses) + _sum(_toppingOptions, _selectedToppings) + (_fulfillment == 'Delivery' ? 2.5 : 0);
    final baseName = (base['name'] ?? 'Pizza').toString();
    final image = PizzaApiService.resolveImageUrl(catalogImage(base));
    final wide = MediaQuery.sizeOf(context).width > 900;
    return Scaffold(
      backgroundColor: PizzaPeteTheme.cream,
      appBar: AppBar(title: const Text("PIZZA PETE'S  ·  THE PANTRY"), leading: BackButton(onPressed: () => Navigator.pop(context)), actions: [IconButton(tooltip: PizzaPeteTheme.isDark ? 'Switch to light theme' : 'Switch to dark theme', onPressed: PizzaPeteTheme.toggle, icon: Icon(PizzaPeteTheme.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined)), Center(child: Container(margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: PizzaPeteTheme.surfaceLight, borderRadius: BorderRadius.circular(20)), child: Text('★ Pantry open · until 23:00', style: TextStyle(fontSize: 11, color: PizzaPeteTheme.ink))))]),
      body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1480), child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: wide ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(flex: 3, child: _receipt(base, baseName, basePrice, total)), const SizedBox(width: 14),
        Expanded(flex: 5, child: _preview(image)), const SizedBox(width: 14),
        Expanded(flex: 4, child: _pantry()),
      ]) : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_preview(image), const SizedBox(height: 14), _pantry(), const SizedBox(height: 14), _receipt(base, baseName, basePrice, total)]))))),
    );
  }

  Widget _receipt(Map<String, dynamic> base, String baseName, double basePrice, double total) => Card(color: PizzaPeteTheme.surface, child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text("PIZZA PETE'S  ·  YOUR PIZZA", style: TextStyle(letterSpacing: 1.6, color: PizzaPeteTheme.tomato, fontWeight: FontWeight.bold, fontSize: 10)),
    const SizedBox(height: 8), Text('Your creation', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFamily: 'Georgia', fontWeight: FontWeight.bold)),
    Text('ORDER NO. $_orderNo  ·  ${_dough.toUpperCase()} · 30 CM', style: const TextStyle(fontSize: 10, letterSpacing: 1.1)),
    const Divider(height: 24),
    _receiptLine('Dough · $_dough', PizzaPeteLocale.price(basePrice + _doughs[_dough]!)),
    if (_selectedSauces.isNotEmpty) _receiptLine('Sauce · ${_selectedSauces.join(', ')}', PizzaPeteLocale.price(_sum(_sauceOptions, _selectedSauces))),
    if (_selectedCheeses.isNotEmpty) _receiptLine('Cheese · ${_selectedCheeses.join(', ')}', PizzaPeteLocale.price(_sum(_cheeseOptions, _selectedCheeses))),
    if (_selectedToppings.isNotEmpty) _receiptLine('Toppings · ${_selectedToppings.join(', ')}', PizzaPeteLocale.price(_sum(_toppingOptions, _selectedToppings))),
    const SizedBox(height: 12), const Text('How would you like it?'), const SizedBox(height: 6),
    SegmentedButton<String>(segments: [ButtonSegment(value: 'Pickup', label: Text('${PizzaPeteLocale.text('Pickup')} · ${PizzaPeteLocale.text('Free')}')), ButtonSegment(value: 'Delivery', label: Text('${PizzaPeteLocale.text('Delivery')} · +${PizzaPeteLocale.price(2.5)}'))], selected: {_fulfillment}, onSelectionChanged: (selection) => setState(() => _fulfillment = selection.first)),
    const Divider(height: 24), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)), Text(PizzaPeteLocale.price(total), style: TextStyle(color: PizzaPeteTheme.tomato, fontSize: 22, fontWeight: FontWeight.w900))]),
        const SizedBox(height: 14), SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _baking ? null : () => _bake(base, basePrice), icon: _baking ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.local_fire_department), label: Text(_baking ? 'Baking…' : widget.initialItem == null ? 'Into the oven →' : 'Save & bake again →'))),
    const SizedBox(height: 6), const Center(child: Text('From order: nothing is charged!', style: TextStyle(fontSize: 11))),
  ])));

  Widget _receiptLine(String name, String price) => Padding(padding: const EdgeInsets.only(bottom: 11), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Text(name)), Text(price, style: const TextStyle(fontWeight: FontWeight.w700))]));

  Widget _preview(String image) => Card(color: PizzaPeteTheme.surfaceLight, child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
    Text('MADE BY YOU', style: TextStyle(letterSpacing: 2, color: PizzaPeteTheme.tomato, fontWeight: FontWeight.bold, fontSize: 10)),
    Text('Made by you.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFamily: 'Georgia', fontWeight: FontWeight.bold)),
    Text('${_dough.toUpperCase()} · 30 CM', style: const TextStyle(letterSpacing: 1.2, fontSize: 10)),
    const SizedBox(height: 12),
    LayoutBuilder(builder: (context, constraints) { final size = math.min(constraints.maxWidth - 24, 420.0); return AnimatedRotation(turns: _turns.toDouble(), duration: const Duration(milliseconds: 650), curve: Curves.easeInOut, child: SizedBox(width: size, height: size, child: Stack(children: [
      Positioned.fill(child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: const Color(0xFFC18149), border: Border.all(color: const Color(0xFFE0B16C), width: 8), boxShadow: const [BoxShadow(color: Color(0x44351F0F), blurRadius: 22, offset: Offset(0, 10))]), child: ClipOval(child: Stack(fit: StackFit.expand, children: [
        Image.network(image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Image.asset('assets/images/pizza_hero_poster.png', fit: BoxFit.cover)),
        ColoredBox(color: const Color(0x22C9341F)),
        CustomPaint(painter: _MeltedCheesePainter()),
        for (final topping in _selectedToppings) for (var i = 0; i < 4; i++) _ingredientPiece(topping, i),
      ])))),
      Positioned(left: 0, right: 0, top: 0, child: Center(child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), color: const Color(0xFFF4E6C7), child: const Text("PIZZA PETE'S · NAPOLI", style: TextStyle(fontSize: 9, letterSpacing: 1, fontWeight: FontWeight.bold))))),
    ]))); }),
    Row(mainAxisAlignment: MainAxisAlignment.center, children: [IconButton(onPressed: () => setState(() => _turns--), icon: const Icon(Icons.rotate_left)), const Text('Tap to add. Drag to place.'), IconButton(onPressed: () => setState(() => _turns++), icon: const Icon(Icons.rotate_right))]),
    Row(mainAxisAlignment: MainAxisAlignment.center, children: ['Dough', 'Sauce', 'Cheese', 'Toppings'].asMap().entries.map((entry) => Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: Chip(label: Text('${entry.key + 1} ${entry.value}', style: const TextStyle(fontSize: 10)), backgroundColor: _stage == entry.value ? PizzaPeteTheme.tomato : PizzaPeteTheme.surface, labelStyle: TextStyle(color: _stage == entry.value ? Colors.white : PizzaPeteTheme.ink)))).toList()),
  ])));

  Widget _ingredientPiece(String name, int i) {
    const positions = [Offset(.23, .28), Offset(.68, .3), Offset(.43, .66), Offset(.72, .67)];
    final p = positions[(i + name.hashCode.abs()) % positions.length];
    final url = _photos[name] ?? _photos['Fresh Basil']!;
    return Align(alignment: Alignment(p.dx * 2 - 1, p.dy * 2 - 1), child: Transform.rotate(angle: ((name.hashCode + i * 31) % 100) / 100 * .8 - .4, child: ClipPath(clipper: _FoodPieceClipper(name), child: SizedBox(width: name == 'Salami Piccante' ? 49 : 43, height: name == 'Red Onion' ? 27 : 36, child: Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox())))));
  }

  Widget _pantry() {
    final Map<String, double> choices = switch (_stage) {'Dough' => _doughs, 'Sauce' => _sauceOptions, 'Cheese' => _cheeseOptions, _ => _toppingOptions};
    final Set<String> selected = switch (_stage) {'Dough' => {_dough}, 'Sauce' => _selectedSauces, 'Cheese' => _selectedCheeses, _ => _selectedToppings};
    final header = switch (_stage) {'Dough' => 'Choose the base. — Stretched by hand this morning.', 'Sauce' => 'Ladle the sauce. — Tap one again to remove it.', 'Cheese' => 'Scatter the cheese. — Freshly melted.', _ => 'Dress it up. — Choose your toppings.'};
    return Card(color: PizzaPeteTheme.surface, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('THE PANTRY', style: TextStyle(letterSpacing: 2, color: PizzaPeteTheme.tomato, fontWeight: FontWeight.bold, fontSize: 10)),
      const SizedBox(height: 5), Text('Dress it up.', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFamily: 'Georgia', fontWeight: FontWeight.bold)), Text(header),
      const SizedBox(height: 13),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: ['Dough', 'Sauce', 'Cheese', 'Toppings'].map((stage) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChoiceChip(label: Text(stage), selected: _stage == stage, onSelected: (_) => setState(() => _stage = stage)),
        )).toList()),
      ),
      const SizedBox(height: 12),
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 9,
        crossAxisSpacing: 9,
        childAspectRatio: 1.15,
        children: choices.entries.map((entry) {
          final active = selected.contains(entry.key);
          return InkWell(
            onTap: () => _select(entry.key),
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              decoration: BoxDecoration(color: active ? PizzaPeteTheme.surfaceLight : PizzaPeteTheme.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: active ? PizzaPeteTheme.tomato : PizzaPeteTheme.border, width: active ? 2 : 1)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
                    child: Stack(fit: StackFit.expand, children: [
                      Image.network(_photos[entry.key] ?? '', fit: BoxFit.cover, errorBuilder: (_, __, ___) => ColoredBox(color: PizzaPeteTheme.surfaceLight)),
                      if (active) Align(alignment: Alignment.topRight, child: Padding(padding: const EdgeInsets.all(7), child: Icon(Icons.check_circle, color: PizzaPeteTheme.tomato))),
                    ]),
                  ),
                ),
                Padding(padding: const EdgeInsets.fromLTRB(9, 7, 9, 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(entry.key, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: PizzaPeteTheme.ink, fontWeight: FontWeight.bold, fontSize: 12)), Text(PizzaPeteLocale.price(entry.value), style: TextStyle(color: PizzaPeteTheme.tomato, fontWeight: FontWeight.w700, fontSize: 11))])),
              ]),
            ),
          );
        }).toList(),
      ),
    ])));
  }

  void _select(String name) => setState(() {
    switch (_stage) {
      case 'Dough': _dough = name; break;
      case 'Sauce': _selectedSauces.contains(name) ? _selectedSauces.remove(name) : _selectedSauces.add(name); break;
      case 'Cheese': _selectedCheeses.contains(name) ? _selectedCheeses.remove(name) : _selectedCheeses.add(name); break;
      default: _selectedToppings.contains(name) ? _selectedToppings.remove(name) : _selectedToppings.length < 8 ? _selectedToppings.add(name) : null; break;
    }
  });

  Future<void> _bake(Map<String, dynamic> base, double basePrice) async {
    setState(() => _baking = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final sauces = _selectedSauces.isEmpty ? 'No sauce' : _selectedSauces.join(' + ');
    final cheeses = _selectedCheeses.isEmpty ? 'No cheese' : _selectedCheeses.join(' + ');
    final customization = _config;
    widget.onAdd({'catalogId': base['id'], 'name': 'Your custom pizza · Nº $_orderNo', 'description': '$_dough · $sauces · $cheeses · ${_selectedToppings.join(', ')}', 'imageUrl': catalogImage(base), 'customization': customization}, basePrice + _doughs[_dough]! + _sum(_sauceOptions, _selectedSauces) + _sum(_cheeseOptions, _selectedCheeses) + _sum(_toppingOptions, _selectedToppings) + (_fulfillment == 'Delivery' ? 2.5 : 0));
    _nextOrderNo = ++_orderNo;
    if (!mounted) return;
    setState(() => _baking = false);
    Navigator.pop(context);
  }
}

class _MeltedCheesePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x75FFF2D1)..style = PaintingStyle.fill;
    for (final p in const [Offset(.29, .32), Offset(.62, .35), Offset(.49, .61), Offset(.72, .64), Offset(.30, .70)]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(size.width * p.dx, size.height * p.dy), width: size.width * .13, height: size.height * .10), paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FoodPieceClipper extends CustomClipper<Path> {
  const _FoodPieceClipper(this.name);
  final String name;
  @override
  Path getClip(Size s) {
    final p = Path(); final w = s.width, h = s.height;
    if (name == 'Salami Piccante') { p.addOval(Rect.fromLTWH(w * .12, h * .08, w * .76, h * .84)); }
    else if (name == 'Field Mushrooms') { p.moveTo(w * .08, h * .7); p.quadraticBezierTo(w * .18, h * .08, w * .72, h * .16); p.quadraticBezierTo(w, h * .24, w * .92, h * .68); p.quadraticBezierTo(w * .56, h * .88, w * .08, h * .7); p.close(); }
    else if (name == 'Taggiasca Olives' || name == 'Red Onion') { p.addOval(Rect.fromLTWH(w * .05, h * .18, w * .9, h * .64)); }
    else if (name == 'Roasted Peppers' || name == 'Green Chili') { p.moveTo(0, h * .62); p.cubicTo(w * .22, h * .04, w * .7, h, w, h * .3); p.lineTo(w * .86, h * .66); p.cubicTo(w * .58, h * 1.04, w * .26, h * .18, 0, h * .62); p.close(); }
    else { p.moveTo(w * .08, h * .84); p.quadraticBezierTo(w * .04, h * .15, w * .9, h * .12); p.quadraticBezierTo(w * .9, h * .82, w * .08, h * .84); p.close(); }
    return p;
  }
  @override
  bool shouldReclip(covariant _FoodPieceClipper oldClipper) => name != oldClipper.name;
}
