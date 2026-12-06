import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import '../services/pizza_api_service.dart';
import '../pizza_pete_theme.dart';
import '../utils/pizza_parsers.dart';
import '../utils/app_locale.dart';
import '../widgets/cart_tab.dart';
import '../widgets/menu_tab.dart';
import '../widgets/pizza_builder_sheet.dart';
import '../widgets/orders_tab.dart';
import '../widgets/profile_tab.dart';
import 'auth_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isGuest;
  final VoidCallback? onSignIn;
  const HomeScreen({super.key, this.isGuest = false, this.onSignIn});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = PizzaApiService();
  final _profileKey = GlobalKey<FormState>();
  final _name = TextEditingController(), _email = TextEditingController(), _phone = TextEditingController(), _address = TextEditingController(), _deliveryNotes = TextEditingController();
  int _page = 0;
  bool _catalogLoading = true, _ordersLoading = false, _profileLoading = false, _ordering = false, _saving = false;
  String? _catalogError, _ordersError, _profileError;
  Uint8List? _avatarBytes;
  List<Map<String,dynamic>> _catalog = [], _orders = [];
  final Map<int,int> _cart = {};
  final Map<int,Map<String,dynamic>> _customCartItems = {};
  final Set<int> _favorites = {};
  int _nextCustomId = -1;

  @override
  void initState() { super.initState(); PizzaPeteLocale.load().then((_) { if (mounted) setState(() {}); }); _loadCatalog(); _loadFavorites(); _loadSavedCart(); if (!widget.isGuest) { _loadOrders(); _loadProfile(); } }
  @override
  void dispose() { _name.dispose(); _email.dispose(); _phone.dispose(); _address.dispose(); _deliveryNotes.dispose(); super.dispose(); }
  List<Map<String,dynamic>> _maps(dynamic v) => v is List ? v.whereType<Map>().map((x)=>Map<String,dynamic>.from(x)).toList() : [];
  void _message(String s,{bool error=false}) { if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s),backgroundColor:error?Colors.red:Colors.green)); }

  Future<void> _loadCatalog() async { setState(()=>_catalogLoading=true); try { final v=await _api.getCatalog(); if(mounted)setState(()=>_catalog=_maps(v)); } on DioException catch(e){if(mounted)setState(()=>_catalogError=extractDioError(e,'Menu unavailable'));} finally{if(mounted)setState(()=>_catalogLoading=false);} }
  Future<void> _loadFavorites() async { final values=await _api.getFavorites(); if(mounted)setState(()=>_favorites..clear()..addAll(values)); }
  Future<void> _toggleFavorite(int id) async { setState(()=>_favorites.contains(id)?_favorites.remove(id):_favorites.add(id)); await _api.saveFavorites(_favorites); }
  Future<void> _loadSavedCart() async {
    final saved = await _api.getSavedCart();
    if (saved == null || !mounted) return;
    final quantities = saved['quantities'];
    final custom = saved['customItems'];
    setState(() {
      if (quantities is Map) {
        _cart.addAll(quantities.map((key, value) => MapEntry(
              int.tryParse(key.toString()) ?? 0,
              (value as num).toInt(),
            )));
      }
      if (custom is List) {
        for (final raw in custom) {
          if (raw is! Map) continue;
          final item = Map<String, dynamic>.from(raw);
          final id = parseId(item['id']);
          if (id < 0) {
            _customCartItems[id] = item;
            if (id <= _nextCustomId) _nextCustomId = id - 1;
          }
        }
      }
    });
  }
  void _persistCart() { _api.saveCart(_cart,_customCartItems); }
  Future<void> _loadOrders() async { setState(()=>_ordersLoading=true); try {final v=await _api.getMyOrders();if(mounted)setState(()=>_orders=_maps(v));} on DioException catch(e){if(mounted)setState(()=>_ordersError=extractDioError(e,'Orders unavailable'));} finally{if(mounted)setState(()=>_ordersLoading=false);} }
  Future<void> _loadProfile() async { setState(()=>_profileLoading=true); try {Response? r; for(final p in ['/auth/me','/users/me','/profile']){try{r=await _api.dio.get(p);break;}on DioException catch(e){if(e.response?.statusCode!=404) rethrow;}} final d=r?.data; final u=d is Map?(d['user']??d['data']??d):null; final m=u is Map?u:<String,dynamic>{}; _name.text='${m['fullName']??m['name']??''}';_email.text='${m['email']??''}';_phone.text='${m['phone']??m['phoneNumber']??''}';_address.text='${m['address']??''}'; final photoUrl=m['profilePhotoUrl']?.toString(); if(photoUrl!=null&&photoUrl.isNotEmpty){final photo=await _api.dio.get<List<int>>(photoUrl,options:Options(responseType:ResponseType.bytes));if(mounted&&photo.data!=null)setState(()=>_avatarBytes=Uint8List.fromList(photo.data!));}}on DioException catch(e){if(mounted)setState(()=>_profileError=extractDioError(e,'Profile unavailable'));}finally{if(mounted)setState(()=>_profileLoading=false);} }
  Future<void> _saveProfile() async {if(_saving||!(_profileKey.currentState?.validate()??false))return;setState(()=>_saving=true);final b={'fullName':_name.text.trim(),'email':_email.text.trim(),'phone':_phone.text.trim(),'address':_address.text.trim(),};try{var ok=false;for(final p in ['/auth/me','/users/me','/profile']){try{await _api.dio.put(p,data:b);ok=true;break;}on DioException catch(e){if(e.response?.statusCode!=404&&e.response?.statusCode!=405)rethrow;}}if(!ok)await _api.dio.patch('/auth/me',data:b);_message('Profile updated');}on DioException catch(e){_message(extractDioError(e,'Profile update failed'),error:true);}finally{if(mounted)setState(()=>_saving=false);}}
  Future<void> _pickPhoto() async { try { final photo=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:82,maxWidth:900); if(photo==null)return; final bytes=await photo.readAsBytes(); if(mounted)setState(()=>_avatarBytes=bytes); await _api.dio.post('/users/me/photo',data:FormData.fromMap({'photo':MultipartFile.fromBytes(bytes,filename:photo.name)})); } on DioException catch(e){_message(extractDioError(e,'Photo upload failed'),error:true);} catch(e){_message('Could not open photo picker: ',error:true);} }
  void _setPage(int i){setState(()=>_page=i);if(!widget.isGuest&&i==2)_loadOrders();if(!widget.isGuest&&i==3)_loadProfile();}
  int get _count=>_cart.values.fold(0,(a,b)=>a+b);
  List<Map<String,dynamic>> get _cartCatalog => [..._catalog, ..._customCartItems.values];
  Map<String,dynamic> _itemForCartId(int id) => _cartCatalog.firstWhere((x)=>parseId(x['id']??x['catalogId'])==id,orElse:()=>{});
  double get _total=>_cart.entries.fold(0,(s,e)=>s+catalogPrice(_itemForCartId(e.key))*e.value);
  void _add(int id){if(id>0){setState(()=>_cart[id]=(_cart[id]??0)+1);_persistCart();}}
  void _addCustom(Map<String,dynamic> item,double price){final id=_nextCustomId--;setState((){_customCartItems[id]={...item,'id':id,'baseCatalogId':parseId(item['catalogId']),'prix':price};_cart[id]=1;});_persistCart();}
  void _editCustom(int id) {
    final saved = _customCartItems[id];
    if (saved == null) return;
    final pizzas = _catalog.where((p) => (p['category'] ?? 'PIZZA').toString().toUpperCase() == 'PIZZA').map((p) => Map<String, dynamic>.from(p as Map)).toList();
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => PizzaBuilderPage(
      pizzas: pizzas,
      initialItem: saved,
      onAdd: (updated, price) {
        setState(() => _customCartItems[id] = {...updated, 'id': id, 'baseCatalogId': parseId(updated['catalogId']), 'prix': price});
        _persistCart();
      },
    )));
  }
  void _remove(int id){setState((){if((_cart[id]??1)<=1){_cart.remove(id);_customCartItems.remove(id);}else{_cart[id]=_cart[id]!-1;}});_persistCart();}
  Future<void> _checkout() async {
    if(widget.isGuest){widget.onSignIn?.call();return;}
    if(_cart.isEmpty||_ordering)return;
    final delivery=await showDialog<Map<String,String>>(context:context,builder:(dialogContext){String? error;return StatefulBuilder(builder:(context,setDialogState)=>AlertDialog(title:const Text('Delivery details'),content:SizedBox(width:420,child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:_address,decoration:const InputDecoration(labelText:'Delivery address',prefixIcon:Icon(Icons.location_on_outlined))),const SizedBox(height:12),TextField(controller:_phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'Phone number',prefixIcon:Icon(Icons.phone_outlined))),const SizedBox(height:12),TextField(controller:_deliveryNotes,maxLines:2,decoration:const InputDecoration(labelText:'Delivery notes (optional)')),if(error!=null)Padding(padding:const EdgeInsets.only(top:8),child:Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error)))])),actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const Text('Back')),FilledButton(onPressed:(){if(_address.text.trim().isEmpty||_phone.text.trim().isEmpty){setDialogState(()=>error='Enter your delivery address and phone number.');return;}Navigator.pop(dialogContext,{'address':_address.text.trim(),'phone':_phone.text.trim(),'notes':_deliveryNotes.text.trim()});},child:const Text('Confirm order'))]));});
    if(delivery==null)return;
    setState(()=>_ordering=true);
    try{
      final items=_cart.entries.map((e){final product=_itemForCartId(e.key);final line=<String,dynamic>{'catalogId':parseId(product['baseCatalogId']??product['id']),'quantity':e.value};if(product['customization']!=null)line['customization']=product['customization'];return line;}).toList();
      await _api.placeOrder(items,deliveryAddress:delivery['address']!,deliveryPhone:delivery['phone']!,deliveryInstructions:delivery['notes']);
      if(!mounted)return;setState(() {_cart.clear();_customCartItems.clear();});_persistCart();_message('Order placed');_setPage(2);
    }on DioException catch(e){_message(extractDioError(e,'Order failed'),error:true);}finally{if(mounted)setState(()=>_ordering=false);}
  }
  Future<void> _logout() async {await _api.logout();if(mounted)Navigator.pushReplacement(context,MaterialPageRoute<void>(builder:(_)=>AuthScreen(onAuthenticated:()=>Navigator.pushReplacement(context,MaterialPageRoute<void>(builder:(_)=>const HomeScreen())))));}

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      MenuTab(loading: _catalogLoading, error: _catalogError, catalog: _catalog, cart: _cart, favorites: _favorites, onRetry: _loadCatalog, onAdd: _add, onFavorite: _toggleFavorite, onAddCustom: _addCustom),
      CartTab(cart: _cart, catalog: _cartCatalog, total: _total, placingOrder: _ordering, onAdd: _add, onDecrement: _remove, onCheckout: _checkout, onEdit: _editCustom),
      if (widget.isGuest) _GuestTab(onSignIn: widget.onSignIn) else OrdersTab(loading: _ordersLoading, error: _ordersError, orders: _orders, onRetry: _loadOrders),
      if (!widget.isGuest) ProfileTab(loading: _profileLoading, saving: _saving, error: _profileError, formKey: _profileKey, fullNameCtrl: _name, emailCtrl: _email, phoneCtrl: _phone, addressCtrl: _address, avatarBytes: _avatarBytes, onPickPhoto: _pickPhoto, onSave: _saveProfile),
    ];
    final titles = widget.isGuest ? ['Menu', 'Cart', 'Profile'] : ['Menu', 'Cart', 'Orders', 'Profile'];
    return Directionality(
      textDirection: PizzaPeteLocale.current == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        drawer: Drawer(backgroundColor: PizzaPeteTheme.cream, child: SafeArea(child: Column(children: [
          DrawerHeader(decoration: BoxDecoration(color: PizzaPeteTheme.surfaceLight), child: Align(alignment: Alignment.bottomLeft, child: Text("Pizza Pete's", style: TextStyle(color: PizzaPeteTheme.ink, fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Georgia')))),
          ListTile(leading: const Icon(Icons.home_outlined), title: Text(PizzaPeteLocale.text('Menu')), onTap: () { Navigator.pop(context); _setPage(0); }),
          ListTile(leading: const Icon(Icons.shopping_bag_outlined), title: Text('${PizzaPeteLocale.text('Cart')} ($_count)'), onTap: () { Navigator.pop(context); _setPage(1); }),
          if (!widget.isGuest) ListTile(leading: const Icon(Icons.receipt_long), title: Text(PizzaPeteLocale.text('Orders')), onTap: () { Navigator.pop(context); _setPage(2); }),
          if (widget.isGuest) ListTile(leading: const Icon(Icons.login), title: const Text('Sign in / Create account'), onTap: () { Navigator.pop(context); widget.onSignIn?.call(); }),
        ]))),
        appBar: AppBar(
          leading: Builder(builder: (c) => IconButton(icon: const Icon(Icons.menu), onPressed: () => Scaffold.of(c).openDrawer())),
          title: Text(PizzaPeteLocale.text(titles[_page]), style: const TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              tooltip: PizzaPeteTheme.isDark ? 'Switch to light theme' : 'Switch to dark theme',
              onPressed: PizzaPeteTheme.toggle,
              icon: Icon(PizzaPeteTheme.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            ),
            PopupMenuButton<String>(tooltip: 'Language', initialValue: PizzaPeteLocale.current, icon: const Icon(Icons.language), onSelected: (value) { PizzaPeteLocale.setLanguage(value); setState(() {}); }, itemBuilder: (_) => const [PopupMenuItem(value: 'en', child: Text('English')), PopupMenuItem(value: 'fr', child: Text('Français')), PopupMenuItem(value: 'ar', child: Text('العربية'))]),
            if (widget.isGuest) TextButton(onPressed: widget.onSignIn, child: const Text('Sign in')) else IconButton(tooltip: PizzaPeteLocale.text('Profile'), onPressed: () => _setPage(3), icon: CircleAvatar(radius: 17, backgroundColor: PizzaPeteTheme.surfaceLight, backgroundImage: _avatarBytes == null ? null : MemoryImage(_avatarBytes!), child: _avatarBytes == null ? Icon(Icons.person, color: PizzaPeteTheme.tomato) : null)),
            if (!widget.isGuest) IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
          ],
        ),
        body: IndexedStack(index: _page, children: pages),
      ),
    );
  }
}

class _GuestTab extends StatelessWidget {const _GuestTab({required this.onSignIn});final VoidCallback? onSignIn;@override Widget build(BuildContext c)=>Center(child:FilledButton(onPressed:onSignIn,child:const Text('Sign in or create account')));}

