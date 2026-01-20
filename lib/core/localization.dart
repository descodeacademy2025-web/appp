import 'package:flutter/material.dart';

/// Localization keys and translations for the app
class AppStrings {
  // App Info
  static const appName = 'appName';
  static const appTitle = 'appTitle';

  // Navigation
  static const home = 'home';
  static const menu = 'menu';
  static const cart = 'cart';
  static const emptyCart = 'emptyCart';
  static const orders = 'orders';
  static const profile = 'profile';
  static const settings = 'settings';

  // Authentication
  static const login = 'login';
  static const logout = 'logout';
  static const register = 'register';
  static const email = 'email';
  static const password = 'password';
  static const confirmPassword = 'confirmPassword';
  static const name = 'name';
  static const phone = 'phone';
  static const address = 'address';

  // Actions
  static const addToCart = 'addToCart';
  static const placeOrder = 'placeOrder';
  static const checkout = 'checkout';
  static const cancel = 'cancel';
  static const confirm = 'confirm';
  static const submit = 'submit';
  static const save = 'save';
  static const edit = 'edit';
  static const delete = 'delete';

  // Order Related
  static const order = 'order';
  static const orders_list = 'orders_list';
  static const orderTotal = 'orderTotal';
  static const orderStatus = 'orderStatus';
  static const trackOrder = 'trackOrder';
  static const addOns = 'addOns';
  static const extras = 'extras';
  static const selectAddOns = 'selectAddOns';
  static const deliveryFee = 'deliveryFee';
  static const subtotal = 'subtotal';
  static const total = 'total';
  static const freeDelivery = 'freeDelivery';

  // Order Status
  static const pending = 'pending';
  static const preparing = 'preparing';
  static const ready = 'ready';
  static const assigned = 'assigned';
  static const onTheWay = 'onTheWay';
  static const delivered = 'delivered';
  static const cancelled = 'cancelled';

  // Delivery
  static const delivery = 'delivery';
  static const deliveryAddress = 'deliveryAddress';
  static const deliveryDetails = 'deliveryDetails';
  static const estimatedTime = 'estimatedTime';
  static const currentLocation = 'currentLocation';

  // Admin
  static const admin = 'admin';
  static const adminPanel = 'adminPanel';
  static const manageMenu = 'manageMenu';
  static const manageFees = 'manageFees';
  static const manageAddOns = 'manageAddOns';
  static const baseFee = 'baseFee';
  static const minOrder = 'minOrder';
  static const freeAbove = 'freeAbove';

  // Errors
  static const error = 'error';
  static const errorLoading = 'errorLoading';
  static const invalidEmail = 'invalidEmail';
  static const invalidPassword = 'invalidPassword';
  static const fieldRequired = 'fieldRequired';
  static const noOrders = 'noOrders';
  static const noAddOns = 'noAddOns';

  // Success
  static const success = 'success';
  static const orderPlaced = 'orderPlaced';
  static const orderCancelled = 'orderCancelled';
  static const settingsSaved = 'settingsSaved';

  // Language
  static const language = 'language';
  static const englishLanguage = 'englishLanguage';
  static const arabicLanguage = 'arabicLanguage';
}

/// Localization data
class LocalizationData {
  static const Map<String, Map<String, String>> translations = {
    'en': {
      // App Info
      AppStrings.appName: 'Sandwich Delivery',
      AppStrings.appTitle: 'Sandwich Delivery App',

      // Navigation
      AppStrings.home: 'Home',
      AppStrings.menu: 'Menu',
      AppStrings.cart: 'Cart',
      AppStrings.emptyCart: 'Your cart is empty',
      AppStrings.orders: 'Orders',
      AppStrings.profile: 'Profile',
      AppStrings.settings: 'Settings',

      // Authentication
      AppStrings.login: 'Login',
      AppStrings.logout: 'Logout',
      AppStrings.register: 'Register',
      AppStrings.email: 'Email',
      AppStrings.password: 'Password',
      AppStrings.confirmPassword: 'Confirm Password',
      AppStrings.name: 'Name',
      AppStrings.phone: 'Phone',
      AppStrings.address: 'Address',

      // Actions
      AppStrings.addToCart: 'Add to Cart',
      AppStrings.placeOrder: 'Place Order',
      AppStrings.checkout: 'Checkout',
      AppStrings.cancel: 'Cancel',
      AppStrings.confirm: 'Confirm',
      AppStrings.submit: 'Submit',
      AppStrings.save: 'Save',
      AppStrings.edit: 'Edit',
      AppStrings.delete: 'Delete',

      // Order Related
      AppStrings.order: 'Order',
      AppStrings.orders_list: 'My Orders',
      AppStrings.orderTotal: 'Order Total',
      AppStrings.orderStatus: 'Order Status',
      AppStrings.trackOrder: 'Track Order',
      AppStrings.addOns: 'Add-ons',
      AppStrings.extras: 'Extras',
      AppStrings.selectAddOns: 'Select Add-ons',
      AppStrings.deliveryFee: 'Delivery Fee',
      AppStrings.subtotal: 'Subtotal',
      AppStrings.total: 'Total',
      AppStrings.freeDelivery: 'Free Delivery',

      // Order Status
      AppStrings.pending: 'Pending',
      AppStrings.preparing: 'Preparing',
      AppStrings.ready: 'Ready',
      AppStrings.assigned: 'Assigned',
      AppStrings.onTheWay: 'On the Way',
      AppStrings.delivered: 'Delivered',
      AppStrings.cancelled: 'Cancelled',

      // Delivery
      AppStrings.delivery: 'Delivery',
      AppStrings.deliveryAddress: 'Delivery Address',
      AppStrings.deliveryDetails: 'Delivery Details',
      AppStrings.estimatedTime: 'Estimated Time',
      AppStrings.currentLocation: 'Current Location',

      // Admin
      AppStrings.admin: 'Admin',
      AppStrings.adminPanel: 'Admin Panel',
      AppStrings.manageMenu: 'Manage Menu',
      AppStrings.manageFees: 'Manage Fees',
      AppStrings.manageAddOns: 'Manage Add-ons',
      AppStrings.baseFee: 'Base Fee',
      AppStrings.minOrder: 'Min Order Amount',
      AppStrings.freeAbove: 'Free Delivery Above',

      // Errors
      AppStrings.error: 'Error',
      AppStrings.errorLoading: 'Error loading data',
      AppStrings.invalidEmail: 'Invalid email',
      AppStrings.invalidPassword: 'Invalid password',
      AppStrings.fieldRequired: 'This field is required',
      AppStrings.noOrders: 'No orders yet',
      AppStrings.noAddOns: 'No add-ons available',

      // Success
      AppStrings.success: 'Success',
      AppStrings.orderPlaced: 'Order placed successfully',
      AppStrings.orderCancelled: 'Order cancelled',
      AppStrings.settingsSaved: 'Settings saved',

      // Language
      AppStrings.language: 'Language',
      AppStrings.englishLanguage: 'English',
      AppStrings.arabicLanguage: 'العربية',
    },
    'ar': {
      // App Info
      AppStrings.appName: 'توصيل الساندويتش',
      AppStrings.appTitle: 'تطبيق توصيل الساندويتش',

      // Navigation
      AppStrings.home: 'الرئيسية',
      AppStrings.menu: 'القائمة',
      AppStrings.cart: 'سلة التسوق',      AppStrings.emptyCart: 'السلة فارغة',      AppStrings.orders: 'الطلبات',
      AppStrings.profile: 'الملف الشخصي',
      AppStrings.settings: 'الإعدادات',

      // Authentication
      AppStrings.login: 'تسجيل الدخول',
      AppStrings.logout: 'تسجيل الخروج',
      AppStrings.register: 'إنشاء حساب',
      AppStrings.email: 'البريد الإلكتروني',
      AppStrings.password: 'كلمة المرور',
      AppStrings.confirmPassword: 'تأكيد كلمة المرور',
      AppStrings.name: 'الاسم',
      AppStrings.phone: 'رقم الهاتف',
      AppStrings.address: 'العنوان',

      // Actions
      AppStrings.addToCart: 'أضف إلى السلة',
      AppStrings.placeOrder: 'تأكيد الطلب',
      AppStrings.checkout: 'الدفع',
      AppStrings.cancel: 'إلغاء',
      AppStrings.confirm: 'تأكيد',
      AppStrings.submit: 'إرسال',
      AppStrings.save: 'حفظ',
      AppStrings.edit: 'تعديل',
      AppStrings.delete: 'حذف',

      // Order Related
      AppStrings.order: 'الطلب',
      AppStrings.orders_list: 'طلباتي',
      AppStrings.orderTotal: 'إجمالي الطلب',
      AppStrings.orderStatus: 'حالة الطلب',
      AppStrings.trackOrder: 'تتبع الطلب',
      AppStrings.addOns: 'إضافات',
      AppStrings.extras: 'اختيارات إضافية',
      AppStrings.selectAddOns: 'اختر الإضافات',
      AppStrings.deliveryFee: 'رسم التوصيل',
      AppStrings.subtotal: 'المجموع الفرعي',
      AppStrings.total: 'الإجمالي',
      AppStrings.freeDelivery: 'توصيل مجاني',

      // Order Status
      AppStrings.pending: 'قيد الانتظار',
      AppStrings.preparing: 'قيد التحضير',
      AppStrings.ready: 'جاهز',
      AppStrings.assigned: 'تم التعيين',
      AppStrings.onTheWay: 'في الطريق',
      AppStrings.delivered: 'تم التوصيل',
      AppStrings.cancelled: 'تم الإلغاء',

      // Delivery
      AppStrings.delivery: 'التوصيل',
      AppStrings.deliveryAddress: 'عنوان التوصيل',
      AppStrings.deliveryDetails: 'تفاصيل التوصيل',
      AppStrings.estimatedTime: 'الوقت المتوقع',
      AppStrings.currentLocation: 'الموقع الحالي',

      // Admin
      AppStrings.admin: 'الإدارة',
      AppStrings.adminPanel: 'لوحة التحكم',
      AppStrings.manageMenu: 'إدارة القائمة',
      AppStrings.manageFees: 'إدارة الرسوم',
      AppStrings.manageAddOns: 'إدارة الإضافات',
      AppStrings.baseFee: 'الرسم الأساسي',
      AppStrings.minOrder: 'الحد الأدنى للطلب',
      AppStrings.freeAbove: 'توصيل مجاني فوق',

      // Errors
      AppStrings.error: 'خطأ',
      AppStrings.errorLoading: 'حدث خطأ في تحميل البيانات',
      AppStrings.invalidEmail: 'بريد إلكتروني غير صحيح',
      AppStrings.invalidPassword: 'كلمة مرور غير صحيحة',
      AppStrings.fieldRequired: 'هذا الحقل مطلوب',
      AppStrings.noOrders: 'لا توجد طلبات',
      AppStrings.noAddOns: 'لا توجد إضافات متاحة',

      // Success
      AppStrings.success: 'نجح',
      AppStrings.orderPlaced: 'تم الطلب بنجاح',
      AppStrings.orderCancelled: 'تم إلغاء الطلب',
      AppStrings.settingsSaved: 'تم حفظ الإعدادات',

      // Language
      AppStrings.language: 'اللغة',
      AppStrings.englishLanguage: 'English',
      AppStrings.arabicLanguage: 'العربية',
    },
  };

  /// Get translation
  static String translate(String key, Locale locale) {
    final languageCode = locale.languageCode;
    if (translations.containsKey(languageCode)) {
      return translations[languageCode]![key] ?? key;
    }
    return translations['en']![key] ?? key;
  }
}

/// Localization delegate
class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return Future.value(AppLocalizations(locale));
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}

/// App Localizations class
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      AppLocalizationsDelegate();

  /// Get translated string
  String translate(String key) => LocalizationData.translate(key, locale);

  /// Convenience method
  String call(String key) => translate(key);

  /// Check if current locale is RTL (Arabic)
  bool get isRTL => locale.languageCode == 'ar';
}
