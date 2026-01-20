# 📐 نظرة عامة على المعمارية - Architecture Overview

## 🏗️ تصميم Clean Architecture

التطبيق مقسم إلى 3 طبقات رئيسية:

```
┌─────────────────────────────────────────┐
│     PRESENTATION LAYER                  │
│  (الواجهات والشاشات)                     │
│  ├─ Screens/                            │
│  └─ Widgets/                            │
├─────────────────────────────────────────┤
│     DOMAIN LAYER                        │
│  (الكائنات والمنطق الأساسي)               │
│  ├─ Models/                             │
│  ├─ Providers/                          │
│  └─ Business Logic                      │
├─────────────────────────────────────────┤
│     DATA LAYER                          │
│  (تخزين البيانات والخدمات)                 │
│  ├─ Services/                           │
│  └─ Storage (SharedPreferences)         │
└─────────────────────────────────────────┘
```

---

## 📁 هيكل المشروع

```
lib/
├── main.dart                              # نقطة الدخول الرئيسية
│
├── models/                                # نماذج البيانات
│   ├── user_model.dart                    # المستخدم (Admin, Delivery, Customer)
│   ├── order_model.dart                   # الطلب و CartItem
│   ├── sandwich_model.dart                # السندويتش
│   ├── addon_model.dart                   # الإضافات
│   ├── location_model.dart                # الموقع
│   ├── delivery_fee_model.dart            # رسوم التوصيل
│   └── models.dart                        # تصدير جميع النماذج
│
├── providers/                             # إدارة الحالة (State Management)
│   ├── auth_provider.dart                 # المصادقة والمستخدمين
│   ├── delivery_provider.dart             # ⭐ إدارة التوصيل (جديد)
│   ├── order_provider.dart                # إدارة الطلبات
│   ├── cart_provider.dart                 # سلة التسوق
│   ├── sandwich_provider.dart             # قائمة السندويتشات
│   ├── addon_provider.dart                # الإضافات
│   ├── delivery_fee_provider.dart         # رسوم التوصيل
│   ├── location_provider.dart             # الموقع
│   ├── language_provider.dart             # اللغة
│   └── providers.dart                     # تصدير جميع الـ Providers
│
├── services/                              # الخدمات (Business Logic)
│   ├── auth_service.dart                  # خدمة المصادقة
│   ├── order_service.dart                 # خدمة الطلبات
│   ├── sandwich_service.dart              # خدمة السندويتشات
│   ├── addon_service.dart                 # خدمة الإضافات
│   ├── location_service.dart              # خدمة الموقع
│   ├── delivery_fee_service.dart          # خدمة رسوم التوصيل
│   ├── json_storage_service.dart          # خدمة التخزين
│   └── services.dart                      # تصدير جميع الخدمات
│
├── screens/                               # الشاشات (Presentation)
│   ├── admin/                             # شاشات المسؤول
│   │   ├── admin_home_screen.dart         # الصفحة الرئيسية
│   │   ├── admin_login_screen.dart        # تسجيل الدخول
│   │   ├── admin_menu_screen.dart         # إدارة القائمة
│   │   ├── admin_sandwich_form_screen.dart
│   │   ├── admin_orders_screen.dart       # (قديم - يتم استبداله)
│   │   ├── admin_order_detail_screen.dart
│   │   ├── admin_delivery_fee_screen.dart
│   │   ├── admin_new_orders_screen.dart           # ⭐ جديد
│   │   ├── admin_orders_with_delivery_screen.dart # ⭐ جديد
│   │   ├── admin_completed_orders_screen.dart     # ⭐ جديد
│   │   ├── admin_delivery_users_screen.dart       # ⭐ جديد
│   │   └── admin_delivery_statistics_screen.dart  # ⭐ جديد
│   │
│   ├── customer/                          # شاشات العميل
│   │   ├── customer_welcome_screen.dart
│   │   ├── customer_home_screen.dart
│   │   ├── customer_menu_screen.dart
│   │   ├── customer_cart_screen.dart
│   │   ├── customer_checkout_screen.dart
│   │   ├── customer_orders_screen.dart
│   │   ├── order_tracking_screen.dart
│   │   └── sandwich_detail_screen.dart
│   │
│   └── delivery/                          # شاشات العامل
│       ├── delivery_login_screen.dart
│       ├── delivery_home_screen.dart
│       ├── delivery_order_detail_screen.dart
│       └── delivery_history_screen.dart
│
├── theme/                                 # التصميم والألوان
│   ├── app_theme.dart                     # المظهر الرئيسي
│   └── (ملفات أخرى)
│
├── core/                                  # نوى التطبيق
│   ├── localization.dart                  # دعم اللغات
│   └── app_localizations.dart
│
├── utils/                                 # أدوات مساعدة
│   └── (أدوات عامة)
│
└── widgets/                               # عناصر مشتركة
    └── (الـ Widgets المشتركة)
```

---

## 🔄 دورة حياة البيانات (Data Flow Cycle)

### 1️⃣ User Authentication Flow

```
User Input
    ↓
[Login Screen]
    ↓
[AuthProvider.login()]
    ↓
[AuthService.login()]
    ↓
[JsonStorageService.readJsonList()]
    ↓
[SharedPreferences]
    ↓
[AuthProvider stores current user]
    ↓
[UI updates based on UserRole]
    ↓
Navigate to appropriate screen (Admin/Customer/Delivery)
```

### 2️⃣ Order Creation Flow

```
Customer adds items
    ↓
[CartProvider.addItem()]
    ↓
[Cart state updates]
    ↓
Customer checkout
    ↓
[OrderProvider.createOrder()]
    ↓
[OrderService.createOrder()]
    ↓
[Order model with timestamp]
    ↓
[Save to JsonStorageService]
    ↓
[SharedPreferences]
    ↓
[Order appears in Admin screens]
```

### 3️⃣ Delivery Assignment Flow

```
Admin selects order
    ↓
[Admin selects delivery user]
    ↓
[OrderProvider.assignOrderToDelivery()]
    ↓
[OrderService.assignOrderToDelivery()]
    ↓
[Update Order with deliveryUserId]
    ↓
[Update Order status to "assigned"]
    ↓
[Save to storage]
    ↓
[Order appears in Delivery screen]
    ↓
[DeliveryProvider.getDeliveryStats() updates]
```

### 4️⃣ Statistics Update Flow

```
User action (create/update/delete)
    ↓
[Service processes action]
    ↓
[Data saved to storage]
    ↓
[Provider notifyListeners()]
    ↓
[UI rebuilds]
    ↓
[Statistics recalculated]
    ↓
[Display updated stats]
```

---

## 🎯 العلاقات بين الـ Providers

```
┌─────────────────────────┐
│   AuthProvider          │
│  (User Management)      │
└────────────┬────────────┘
             │
    ┌────────┴────────┐
    ▼                  ▼
┌──────────────────┐  ┌──────────────────────┐
│ OrderProvider    │  │ DeliveryProvider     │
│ (Order Mgmt)     │  │ (Delivery User Mgmt) │
└──────────────────┘  └──────────────────────┘
    │                          │
    │                          │
    └──────────────┬───────────┘
                   │
             ┌─────▼──────┐
             │ Statistics │
             │  (Earnings)│
             └────────────┘
```

---

## 📊 نموذج البيانات (Data Model)

### User Hierarchy
```
User
├─ id: String
├─ name: String
├─ email: String
├─ phone: String
├─ role: UserRole (customer, admin, delivery)
├─ password: String? (for admin/delivery only)
├─ isActive: bool? (for delivery users)
└─ createdAt: DateTime?
```

### Order Structure
```
Order
├─ id: String
├─ customerId: String
├─ customerName: String
├─ customerPhone: String
├─ items: List<CartItem>
│  └─ CartItem
│     ├─ sandwich: Sandwich
│     └─ quantity: int
├─ addOns: List<OrderAddOn>
│  └─ OrderAddOn
│     ├─ addOnId: String
│     ├─ name: String
│     ├─ price: double
│     └─ quantity: int
├─ itemsTotal: double
├─ addOnsTotal: double
├─ deliveryFee: double
├─ totalPrice: double
├─ deliveryLocation: AppLocation
├─ customerAddress: String (text-based)
├─ status: OrderStatus
├─ createdAt: DateTime
├─ updatedAt: DateTime?
├─ deliveryUserId: String?
├─ deliveryUserName: String?
└─ notes: String?
```

### DeliveryStats Structure
```
DeliveryStats
├─ deliveryUserId: String
├─ deliveryUserName: String
├─ totalOrdersDelivered: int
├─ totalOrdersInProgress: int
├─ totalOrdersCancelled: int
├─ totalEarnings: double
├─ averageDeliveryTime: double
└─ totalActiveOrders: int
```

---

## 🔐 طبقات الأمان

### 1. Authentication Layer
```
┌──────────────┐
│ AuthProvider │
├──────────────┤
│ - login()    │
│ - logout()   │
│ - isAuth()   │
└──────────────┘
```

### 2. Authorization Layer
```
┌───────────────────┐
│ Role-based Access │
├───────────────────┤
│ - isAdmin()       │
│ - isCustomer()    │
│ - isDelivery()    │
└───────────────────┘
```

### 3. Data Validation
```
┌─────────────────────┐
│ Input Validation    │
├─────────────────────┤
│ - Email format      │
│ - Password strength │
│ - Phone number      │
│ - Order items       │
└─────────────────────┘
```

---

## 💾 نموذج التخزين (Storage Model)

### SharedPreferences Keys
```
'users'                    → List<User>
'current_user'            → User
'orders'                  → List<Order>
'sandwiches'              → List<Sandwich>
'addons'                  → List<AddOn>
'delivery_fees'           → List<DeliveryFee>
'app_language'            → String
```

---

## 🔄 حالات الطلب (Order Status Transitions)

```
┌─────────┐
│ PENDING │  ← Order created
└────┬────┘
     │
     ▼
┌──────────┐
│ PREPARING│  ← Admin marks as preparing
└────┬─────┘
     │
     ▼
┌──────────┐
│ ASSIGNED │  ← Order assigned to delivery
└────┬─────┘
     │
     ▼
┌──────────┐
│ ON_THE_WAY │  ← Delivery person on the way
└────┬──────┘
     │
     ▼
┌───────────┐
│ DELIVERED │  ← Order delivered successfully
└───────────┘

Or at any stage:
     ↓
┌──────────────┐
│ CANCELLED    │  ← Order cancelled
└──────────────┘
```

---

## 📱 تدفق الملاحة (Navigation Flow)

```
┌──────────────────────┐
│ RoleSelectionScreen  │
└─────┬┬┬───────────────┘
      │││
  ┌───┘│└───────────┐
  │    │            │
  ▼    ▼            ▼
┌──────────┐  ┌──────────┐  ┌──────────────┐
│ CUSTOMER │  │  ADMIN   │  │   DELIVERY   │
└─────┬────┘  └────┬─────┘  └──────┬───────┘
      │            │               │
      │         ┌──┴──┬────┬────┐  │
      │         ▼     ▼    ▼    ▼  │
      │    ┌────────┬──────┬──────┐│
      │    │ New    │With  │ Comp │││
      │    │ Orders │Deliv │eted │││
      │    └────────┴──────┴──────┘│
      │                │           │
      │            ┌───┴────┐      │
      │            ▼        ▼      │
      │      ┌──────────┬─────────┐│
      │      │ Delivery │ Delivery ││
      │      │  Users   │  Stats   ││
      │      └──────────┴─────────┘│
      │                            │
      └────────┬───────────────────┘
               ▼
          ┌─────────────┐
          │ LogoutLogout│
          └─────────────┘
```

---

## 🎨 المكونات الرئيسية (Key Components)

### Models (الكائنات)
- ✅ User (الدور, البيانات الشخصية)
- ✅ Order (الطلب, الحالة, التتبع)
- ✅ Sandwich (السندويتش, السعر)
- ✅ CartItem (العنصر في السلة)
- ✅ DeliveryStats (إحصائيات التوصيل)

### Providers (إدارة الحالة)
- ✅ AuthProvider (المصادقة)
- ✅ OrderProvider (الطلبات)
- ✅ DeliveryProvider (⭐ جديد)
- ✅ CartProvider (السلة)
- ✅ SandwichProvider (القائمة)

### Services (الخدمات)
- ✅ AuthService (خدمة المصادقة)
- ✅ OrderService (خدمة الطلبات)
- ✅ JsonStorageService (التخزين)
- ✅ LocationService (الموقع)

### Screens (الشاشات)
- ✅ Admin Screens (5 شاشات جديدة)
- ✅ Customer Screens (متعددة)
- ✅ Delivery Screens (متعددة)

---

## 📈 مقاييس الأداء (Performance Metrics)

```
Metrics:
├─ تحميل الشاشة:         < 1 ثانية
├─ عملية البحث:          < 500 ms
├─ حفظ البيانات:        < 200 ms
├─ تحديث الإحصائيات:    < 1 ثانية
└─ استهلاك الذاكرة:     < 100 MB
```

---

## 🚀 نقاط التطوير المستقبلية

### Phase 2 (اختياري)
- [ ] تكامل قاعدة بيانات حقيقية (Firebase/SQLite)
- [ ] نظام الإشعارات (Push Notifications)
- [ ] خريطة Google (Google Maps integration)
- [ ] الدفع الإلكتروني (Payment Gateway)
- [ ] التقارير المتقدمة

### Phase 3
- [ ] تطبيق ويب (Web version)
- [ ] نسخة سطح المكتب (Desktop)
- [ ] نظام CRM متقدم
- [ ] تحليلات متقدمة

---

## 📞 الدعم والصيانة

### للأسئلة:
- اقرأ التوثيق في الملفات المرفقة
- تحقق من التعليقات في الكود
- راجع أمثلة الاستخدام

### للأخطاء:
- تحقق من رسائل الخطأ
- تأكد من البيانات المدخلة
- أعد فتح التطبيق إذا لزم الحال

---

**إصدار:** 1.0.0  
**التاريخ:** January 18, 2026  
**الحالة:** ✅ مكتمل
