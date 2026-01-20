import 'package:flutter/material.dart';

/// Localization support for Arabic (RTL)
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// Get localized string by key using AppStrings constants
  String call(String key) {
    final isArabic = locale.languageCode == 'ar';
    final translations = isArabic ? _arabicTranslations : _englishTranslations;
    return translations[key] ?? key;
  }

  /// English translations
  static const Map<String, String> _englishTranslations = {
    // App Info
    'appName': 'Sandwich Delivery',
    'appTitle': 'Sandwich Delivery',

    // Navigation
    'home': 'Home',
    'menu': 'Menu',
    'cart': 'Cart',
    'emptyCart': 'Your cart is empty',
    'orders': 'Orders',
    'profile': 'Profile',
    'settings': 'Settings',

    // Authentication
    'login': 'Login',
    'logout': 'Logout',
    'register': 'Register',
    'email': 'Email',
    'password': 'Password',
    'confirmPassword': 'Confirm Password',
    'name': 'Name',
    'phone': 'Phone',
    'address': 'Address',

    // Actions
    'addToCart': 'Add to Cart',
    'placeOrder': 'Place Order',
    'checkout': 'Proceed to Checkout',
    'cancel': 'Cancel',
    'confirm': 'Confirm',
    'submit': 'Submit',
    'save': 'Save',
    'edit': 'Edit',
    'delete': 'Delete',

    // Order Related
    'order': 'Order',
    'orders_list': 'My Orders',
    'orderTotal': 'Order Total',
    'orderStatus': 'Order Status',
    'trackOrder': 'Track Order',
    'addOns': 'Add-ons',
    'extras': 'Extras',
    'selectAddOns': 'Select Add-ons',
    'deliveryFee': 'Delivery Fee',
    'subtotal': 'Subtotal',
    'total': 'Total',
    'freeDelivery': 'Free Delivery',
    'orderPlaced': 'Order placed successfully',
    'noOrders': 'No orders yet',
    'fieldRequired': 'This field is required',

    // Order Status
    'pending': 'Pending',
    'preparing': 'Preparing',
    'ready': 'Ready',
    'assigned': 'Assigned',
    'onTheWay': 'On the Way',
    'delivered': 'Delivered',
    'cancelled': 'Cancelled',

    // Delivery
    'delivery': 'Delivery',
    'deliveryAddress': 'Delivery Address',
    'deliveryDetails': 'Delivery Details',
    'estimatedTime': 'Estimated Time',
    'currentLocation': 'Current Location',

    // Admin
    'admin': 'Admin',
    'adminPanel': 'Admin Panel',
    'manageMenu': 'Manage Menu',
    'manageFees': 'Manage Delivery Fees',
    'manageAddOns': 'Manage Add-ons',
    'baseFee': 'Base Delivery Fee',
    'minOrder': 'Minimum Order Amount',
    'freeAbove': 'Free Delivery Above',
    'settingsSaved': 'Settings saved successfully',

    // Errors
    'error': 'Error',
    'invalidEmail': 'Invalid email',
    'passwordMismatch': 'Passwords do not match',
    'serverError': 'Server error',
  };

  /// Arabic translations
  static const Map<String, String> _arabicTranslations = {
    // App Info
    'appName': 'توصيل الساندويتش',
    'appTitle': 'توصيل الساندويتش',

    // Navigation
    'home': 'الرئيسية',
    'menu': 'القائمة',
    'cart': 'السلة',
    'emptyCart': 'السلة فارغة',
    'orders': 'الطلبات',
    'profile': 'الملف الشخصي',
    'settings': 'الإعدادات',

    // Authentication
    'login': 'تسجيل الدخول',
    'logout': 'تسجيل الخروج',
    'register': 'التسجيل',
    'email': 'البريد الإلكتروني',
    'password': 'كلمة المرور',
    'confirmPassword': 'تأكيد كلمة المرور',
    'name': 'الاسم',
    'phone': 'رقم الهاتف',
    'address': 'العنوان',

    // Actions
    'addToCart': 'أضف إلى السلة',
    'placeOrder': 'تأكيد الطلب',
    'checkout': 'الدفع',
    'cancel': 'إلغاء',
    'confirm': 'تأكيد',
    'submit': 'إرسال',
    'save': 'حفظ',
    'edit': 'تعديل',
    'delete': 'حذف',

    // Order Related
    'order': 'الطلب',
    'orders_list': 'طلباتي',
    'orderTotal': 'إجمالي الطلب',
    'orderStatus': 'حالة الطلب',
    'trackOrder': 'تتبع الطلب',
    'addOns': 'إضافات',
    'extras': 'اختيارات إضافية',
    'selectAddOns': 'اختر الإضافات',
    'deliveryFee': 'رسم التوصيل',
    'subtotal': 'المجموع الفرعي',
    'total': 'الإجمالي',
    'freeDelivery': 'توصيل مجاني',
    'orderPlaced': 'تم الطلب بنجاح',
    'noOrders': 'لا توجد طلبات بعد',
    'fieldRequired': 'هذا الحقل مطلوب',

    // Order Status
    'pending': 'قيد الانتظار',
    'preparing': 'قيد التحضير',
    'ready': 'جاهز',
    'assigned': 'تم التخصيص',
    'onTheWay': 'في الطريق',
    'delivered': 'تم التسليم',
    'cancelled': 'ملغي',

    // Delivery
    'delivery': 'التوصيل',
    'deliveryAddress': 'عنوان التوصيل',
    'deliveryDetails': 'تفاصيل التوصيل',
    'estimatedTime': 'الوقت المتوقع',
    'currentLocation': 'الموقع الحالي',

    // Admin
    'admin': 'المسؤول',
    'adminPanel': 'لوحة التحكم',
    'manageMenu': 'إدارة القائمة',
    'manageFees': 'إدارة رسوم التوصيل',
    'manageAddOns': 'إدارة الإضافات',
    'baseFee': 'الرسم الأساسي',
    'minOrder': 'الحد الأدنى للطلب',
    'freeAbove': 'توصيل مجاني فوق',
    'settingsSaved': 'تم حفظ الإعدادات بنجاح',

    // Errors
    'error': 'خطأ',
    'invalidEmail': 'بريد إلكتروني غير صحيح',
    'passwordMismatch': 'كلمات المرور غير متطابقة',
    'serverError': 'خطأ في الخادم',
  };

  String translate(String key) {
    final isArabic = locale.languageCode == 'ar';
    final translations = isArabic ? _arabicTranslations : _englishTranslations;
    return translations[key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

