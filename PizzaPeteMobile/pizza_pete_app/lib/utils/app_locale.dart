import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PizzaPeteLocale {
  PizzaPeteLocale._();

  static String current = 'en';
  static const double euroToTnd = 3.358; // BCT interbank reference, 2026-12-01.
  static const _storage = FlutterSecureStorage();

  static Future<void> load() async {
    current = await _storage.read(key: 'pizza_language') ?? current;
  }

  static Future<void> setLanguage(String language) async {
    current = language;
    await _storage.write(key: 'pizza_language', value: language);
  }

  static String price(double euroAmount) =>
      '${(euroAmount * euroToTnd).toStringAsFixed(3)} TND';

  static String text(String value) => _words[current]?[value] ?? value;

  static const Map<String, Map<String, String>> _words = {
    'fr': {
      'Menu': 'Menu', 'Cart': 'Panier', 'Orders': 'Commandes',
      'Profile': 'Profil', 'All': 'Tout', 'Pizzas': 'Pizzas',
      'Drinks': 'Boissons', 'Desserts': 'Desserts', 'Favorites': 'Favoris',
      'Search pizzas': 'Rechercher une pizza', 'Build': 'Composer',
      'A taste of Italy': 'Un goût d’Italie',
      'Freshly made, with love and the finest ingredients.': 'Préparé avec amour et des ingrédients de qualité.',
      'Try again': 'Réessayer', 'Add': 'Ajouter', 'Customize pizza': 'Personnaliser la pizza',
      'Your cart is empty': 'Votre panier est vide',
      'Add a favourite from the menu to get started.': 'Choisissez une pizza dans le menu pour commencer.',
      'Order total': 'Total de la commande', 'Checkout': 'Commander',
      'Place order': 'Passer la commande', 'Placing order…': 'Commande en cours…',
      'Create your pizza': 'Composez votre pizza', 'Dough': 'Pâte',
      'Sauce': 'Sauce', 'Cheese': 'Fromage', 'Toppings': 'Garnitures',
      'Profile updated': 'Profil mis à jour',
      'Into the oven →': 'Au four →', 'Made by you.': 'Créée par vous.',
      'Your creation': 'Votre création', 'Dress it up.': 'Ajoutez vos ingrédients.',
      'Choose the base. — Stretched by hand this morning.': 'Choisissez la pâte, pétrie ce matin.',
      'Ladle the sauce. — Tap one again to remove it.': 'Choisissez la sauce. Touchez à nouveau pour retirer.',
      'Scatter the cheese. — Freshly melted.': 'Ajoutez le fromage, fraîchement fondu.',
      'Dress it up. — Choose your toppings.': 'Choisissez vos garnitures.',
      'Pickup · Free': 'À emporter · Gratuit', 'Delivery · +2.50 €': 'Livraison · +8,395 TND',
      'Pickup': 'À emporter', 'Delivery': 'Livraison', 'Total': 'Total',
      'Tap to add. Drag to place.': 'Touchez pour ajouter. Glissez pour placer.',
      'From order: nothing is charged!': 'Aucun paiement ne sera débité.',
      'Choose profile photo': 'Choisir une photo de profil', 'Change profile photo': 'Changer la photo de profil',
      'Full name': 'Nom complet', 'Email': 'E-mail', 'Phone': 'Téléphone', 'Delivery address': 'Adresse de livraison',
      'Enter your name': 'Saisissez votre nom', 'Enter a valid email': 'Saisissez une adresse e-mail valide', 'Save profile': 'Enregistrer le profil',
      'Welcome back': 'Bon retour', 'Join the family': 'Rejoignez la famille',
      'Sign in for a taste of Italy.': 'Connectez-vous pour goûter à l’Italie.',
      'Create your account and order your favourites.': 'Créez votre compte et commandez vos favoris.',
      'Build it your way. Your choices update the pizza and price.': 'Composez-la à votre goût, le prix se met à jour.',
      'Email address': 'Adresse e-mail', 'Password': 'Mot de passe', 'Phone (optional)': 'Téléphone (facultatif)', 'Delivery address (optional)': 'Adresse de livraison (facultative)',
      'Sign in': 'Se connecter', 'Create account': 'Créer un compte',
    },
    'ar': {
      'Menu': 'القائمة', 'Cart': 'السلة', 'Orders': 'الطلبات',
      'Profile': 'الملف الشخصي', 'All': 'الكل', 'Pizzas': 'بيتزا',
      'Drinks': 'مشروبات', 'Desserts': 'حلويات', 'Favorites': 'المفضلة',
      'Search pizzas': 'ابحث عن بيتزا', 'Build': 'كوّن بيتزتك',
      'A taste of Italy': 'مذاق إيطالي',
      'Freshly made, with love and the finest ingredients.': 'طازجة ومحضرة بحب ومكونات مختارة.',
      'Try again': 'أعد المحاولة', 'Add': 'أضف', 'Customize pizza': 'خصص البيتزا',
      'Your cart is empty': 'سلتك فارغة',
      'Add a favourite from the menu to get started.': 'اختر ما تحب من القائمة للبدء.',
      'Order total': 'إجمالي الطلب', 'Checkout': 'إتمام الطلب',
      'Place order': 'تأكيد الطلب', 'Placing order…': 'جارٍ إرسال الطلب…',
      'Create your pizza': 'كوّن بيتزتك', 'Dough': 'العجين',
      'Sauce': 'الصلصة', 'Cheese': 'الجبن', 'Toppings': 'الإضافات',
      'Profile updated': 'تم تحديث الملف الشخصي',
      'Into the oven →': 'إلى الفرن →', 'Made by you.': 'من إعدادك.',
      'Your creation': 'بيتزتك الخاصة', 'Dress it up.': 'أضف مكوناتك.',
      'Choose the base. — Stretched by hand this morning.': 'اختر العجين المحضر يدوياً هذا الصباح.',
      'Ladle the sauce. — Tap one again to remove it.': 'اختر الصلصة. اضغط مجدداً لإزالتها.',
      'Scatter the cheese. — Freshly melted.': 'أضف الجبن الطازج الذائب.',
      'Dress it up. — Choose your toppings.': 'اختر الإضافات التي تحبها.',
      'Pickup · Free': 'استلام · مجاني', 'Delivery · +2.50 €': 'توصيل · +8.395 د.ت',
      'Pickup': 'استلام', 'Delivery': 'توصيل', 'Total': 'الإجمالي',
      'Tap to add. Drag to place.': 'اضغط للإضافة واسحب لوضع المكونات.',
      'From order: nothing is charged!': 'هذه تجربة توضيحية، لا يتم خصم أي مبلغ.',
      'Choose profile photo': 'اختر صورة الملف الشخصي', 'Change profile photo': 'تغيير صورة الملف الشخصي',
      'Full name': 'الاسم الكامل', 'Email': 'البريد الإلكتروني', 'Phone': 'الهاتف', 'Delivery address': 'عنوان التوصيل',
      'Enter your name': 'أدخل اسمك', 'Enter a valid email': 'أدخل بريداً إلكترونياً صالحاً', 'Save profile': 'حفظ الملف الشخصي',
      'Welcome back': 'مرحباً بعودتك', 'Join the family': 'انضم إلى العائلة',
      'Sign in for a taste of Italy.': 'سجل الدخول لتستمتع بمذاق إيطاليا.',
      'Create your account and order your favourites.': 'أنشئ حساباً واطلب أطباقك المفضلة.',
      'Build it your way. Your choices update the pizza and price.': 'كوّن البيتزا كما تحب وسيتحدث السعر تلقائياً.',
      'Email address': 'البريد الإلكتروني', 'Password': 'كلمة المرور', 'Phone (optional)': 'الهاتف (اختياري)', 'Delivery address (optional)': 'عنوان التوصيل (اختياري)',
      'Sign in': 'تسجيل الدخول', 'Create account': 'إنشاء حساب',
    },
  };
}
