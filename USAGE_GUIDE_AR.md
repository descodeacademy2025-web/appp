# دليل الاستخدام - نظام إدارة التوصيل والطلبات

## 📚 جدول المحتويات
1. [إدارة مستخدمي التوصيل](#إدارة-مستخدمي-التوصيل)
2. [إدارة الطلبات](#إدارة-الطلبات)
3. [الإحصائيات والتقارير](#الإحصائيات-والتقارير)
4. [أمثلة عملية](#أمثلة-عملية)

---

## إدارة مستخدمي التوصيل

### إنشاء حساب توصيل جديد

```dart
// في Admin Delivery Users Screen
// اضغط على زر FAB (+) لفتح حوار الإنشاء

// يتطلب:
- الاسم الكامل (Full Name)
- البريد الإلكتروني (Email)
- كلمة المرور (Password) - على الأقل 6 أحرف
- رقم الهاتف (Phone)

// في الكود:
final success = await deliveryProvider.createDeliveryUser(
  name: 'أحمد محمد',
  email: 'ahmed@example.com',
  password: 'password123',
  phone: '+966501234567',
);

if (success) {
  print('تم إنشاء حساب التوصيل بنجاح');
}
```

### تفعيل/تعطيل مستخدم توصيل

```dart
// تفعيل مستخدم
await deliveryProvider.enableDeliveryUser(deliveryUserId);

// تعطيل مستخدم (دون حذفه)
await deliveryProvider.disableDeliveryUser(deliveryUserId);

// حذف مستخدم بشكل نهائي
await deliveryProvider.deleteDeliveryUser(deliveryUserId);
```

### عرض المستخدمين حسب الحالة

```dart
// جميع المستخدمين النشطين
final activeUsers = deliveryProvider.activeDeliveryUsers;

// جميع المستخدمين المعطلين
final inactiveUsers = deliveryProvider.inactiveDeliveryUsers;

// جميع المستخدمين
final allUsers = deliveryProvider.deliveryUsers;

// عدد المستخدمين
final count = deliveryProvider.activeDeliveryUsersCount;
```

---

## إدارة الطلبات

### عرض الطلبات الجديدة (FCFS)

```dart
// Admin New Orders Screen
// يعرض الطلبات الجديدة مرتبة حسب وقت الإنشاء (الأقدم أولاً)

final newOrders = orderProvider.newOrdersSortedByPriority;

// كل طلب يعرض:
// 1. رقم الأولوية (#1, #2, #3, ...)
// 2. اسم العميل
// 3. تفاصيل الطلب الكاملة
// 4. خيارات الإسناد والتحديث
```

### إسناد طلب لمستخدم توصيل

```dart
// في Admin New Orders Screen
final success = await orderProvider.assignOrderToDelivery(
  orderId: order.id,
  deliveryUserId: deliveryUser.id,
  deliveryUserName: deliveryUser.name,
);

if (success) {
  print('تم إسناد الطلب بنجاح');
  // حالة الطلب تتغير من Pending إلى Assigned
}
```

### تتبع حالة الطلب

```dart
// الحصول على الطلب من قائمة معينة:

// 1. الطلبات الجديدة (Pending)
List<Order> newOrders = orderProvider.newOrdersSortedByPriority;

// 2. الطلبات قيد التسليم (Assigned, On The Way)
List<Order> deliveryOrders = orderProvider.ordersWithDeliverySortedByPriority;

// 3. الطلبات المكتملة (Delivered, Cancelled)
List<Order> completedOrders = orderProvider.completedOrdersSortedByLatest;
```

### تحديث حالة الطلب

```dart
// تحديث الحالة بشكل مباشر
await orderProvider.updateOrderStatus(orderId, OrderStatus.preparing);

// مسار الحالات:
// Pending → Preparing → Assigned → On The Way → Delivered
// أو في أي وقت يمكن الانتقال إلى: Cancelled
```

---

## الإحصائيات والتقارير

### إحصائيات شاملة

```dart
// إجمالي مستخدمي التوصيل
int totalUsers = deliveryProvider.totalDeliveryUsers;

// عدد المستخدمين النشطين
int activeCount = deliveryProvider.activeDeliveryUsersCount;

// إجمالي الطلبات المسلمة
int totalDelivered = deliveryProvider.getTotalDeliveredOrders();

// إجمالي الأرباح
double totalEarnings = deliveryProvider.getTotalEarnings();

// متوسط الأرباح لكل مستخدم
double avgEarnings = deliveryProvider.getAverageEarnings();

// متوسط عدد الطلبات المسلمة لكل مستخدم
double avgDeliveries = deliveryProvider.getAverageDeliveries();
```

### إحصائيات فردية لمستخدم توصيل

```dart
// الحصول على إحصائيات مستخدم معين
final stats = deliveryProvider.getDeliveryStats(deliveryUserId);

if (stats != null) {
  print('الاسم: ${stats.deliveryUserName}');
  print('الطلبات المسلمة: ${stats.totalOrdersDelivered}');
  print('الطلبات الجارية: ${stats.totalOrdersInProgress}');
  print('الطلبات الملغاة: ${stats.totalOrdersCancelled}');
  print('الأرباح الإجمالية: \$${stats.totalEarnings}');
  print('إجمالي الطلبات: ${stats.totalOrders}');
}
```

### أفضل المؤديين

```dart
// الحصول على أفضل 5 مؤديين (حسب عدد الطلبات المسلمة)
final topPerformers = deliveryProvider.getTopPerformers(limit: 5);

for (var i = 0; i < topPerformers.length; i++) {
  final stats = topPerformers[i];
  print('${i + 1}. ${stats.deliveryUserName} - ${stats.totalOrdersDelivered} طلبات');
}
```

### أكثر المستخدمين أرباحاً

```dart
// الحصول على المستخدم ذو الأرباح الأعلى
final topEarner = deliveryProvider.getTopEarner();

if (topEarner != null) {
  print('الأعلى دخلاً: ${topEarner.deliveryUserName}');
  print('الأرباح: \$${topEarner.totalEarnings}');
}
```

### جميع الإحصائيات مرتبة

```dart
// الحصول على جميع الإحصائيات مرتبة حسب عدد الطلبات المسلمة
final allStats = deliveryProvider.getAllStatsSorted();

for (final stats in allStats) {
  print('${stats.deliveryUserName}: ${stats.totalOrdersDelivered} طلبات');
}
```

---

## أمثلة عملية

### مثال 1: إنشاء حساب توصيل وتفعيله

```dart
// خطوة 1: إنشاء الحساب
final created = await deliveryProvider.createDeliveryUser(
  name: 'محمد علي',
  email: 'mohammed@delivery.com',
  password: 'secure123',
  phone: '+966509876543',
);

if (created) {
  // خطوة 2: تحميل جميع المستخدمين لتحديث الواجهة
  await deliveryProvider.loadDeliveryUsers();
  
  // الآن المستخدم الجديد سيظهر في قائمة المستخدمين النشطين
  print('عدد المستخدمين النشطين: ${deliveryProvider.activeDeliveryUsersCount}');
}
```

### مثال 2: إسناد طلب وتتبع حالته

```dart
// خطوة 1: الحصول على الطلب الأول من الطلبات الجديدة
final newOrders = orderProvider.newOrdersSortedByPriority;
if (newOrders.isNotEmpty) {
  final firstOrder = newOrders.first;
  
  // خطوة 2: اختيار مستخدم توصيل نشط
  final activeDeliveryUsers = deliveryProvider.activeDeliveryUsers;
  if (activeDeliveryUsers.isNotEmpty) {
    final deliveryUser = activeDeliveryUsers.first;
    
    // خطوة 3: إسناد الطلب
    final assigned = await orderProvider.assignOrderToDelivery(
      orderId: firstOrder.id,
      deliveryUserId: deliveryUser.id,
      deliveryUserName: deliveryUser.name,
    );
    
    if (assigned) {
      print('تم إسناد الطلب ${firstOrder.id} إلى ${deliveryUser.name}');
      
      // الآن الطلب سينتقل إلى قائمة "ordersWithDeliverySortedByPriority"
      final deliveryOrders = orderProvider.ordersWithDeliverySortedByPriority;
      print('عدد الطلبات قيد التسليم: ${deliveryOrders.length}');
    }
  }
}
```

### مثال 3: عرض تقرير أداء المستخدمين

```dart
// تحميل المستخدمين والإحصائيات
await deliveryProvider.loadDeliveryUsers();

// الحصول على الإحصائيات الشاملة
print('=== تقرير الأداء ===');
print('إجمالي المستخدمين: ${deliveryProvider.totalDeliveryUsers}');
print('المستخدمين النشطين: ${deliveryProvider.activeDeliveryUsersCount}');
print('إجمالي الطلبات المسلمة: ${deliveryProvider.getTotalDeliveredOrders()}');
print('إجمالي الأرباح: \$${deliveryProvider.getTotalEarnings()}');
print('متوسط الأرباح: \$${deliveryProvider.getAverageEarnings().toStringAsFixed(2)}');

// أفضل المؤديين
print('\n=== أفضل 3 مؤديين ===');
final topPerformers = deliveryProvider.getTopPerformers(limit: 3);
for (var i = 0; i < topPerformers.length; i++) {
  final stats = topPerformers[i];
  print('${i + 1}. ${stats.deliveryUserName}');
  print('   - الطلبات: ${stats.totalOrdersDelivered}');
  print('   - الأرباح: \$${stats.totalEarnings.toStringAsFixed(2)}');
}
```

### مثال 4: تحديث حالة الطلب من قبل Admin

```dart
// الحصول على الطلب
final order = orderProvider.ordersWithDeliverySortedByPriority.first;

// تحديث الحالة: Assigned → On The Way
final updated = await orderProvider.updateOrderStatus(
  order.id,
  OrderStatus.onTheWay,
);

if (updated) {
  print('تم تحديث حالة الطلب إلى: في الطريق');
  
  // بعد فترة من الزمن، يتم التحديث إلى Delivered
  await Future.delayed(const Duration(seconds: 30));
  
  await orderProvider.updateOrderStatus(
    order.id,
    OrderStatus.delivered,
  );
  
  print('تم تسليم الطلب بنجاح');
}
```

---

## 🔐 نقاط أمان مهمة

### التحقق من الصلاحيات

```dart
// التحقق من أن المستخدم الحالي هو Admin
if (authProvider.isAdmin) {
  // يمكن إنشاء حسابات توصيل
  // يمكن إدارة الطلبات
  // يمكن عرض الإحصائيات
} else {
  // رفع خطأ أو إعادة توجيه
  print('غير مصرح');
}
```

### التحقق من البيانات

```dart
// التحقق من أن المستخدم نشط قبل الإسناد
final deliveryUser = deliveryProvider.getDeliveryUserById(userId);

if (deliveryUser != null && deliveryUser.isActive == true) {
  // يمكن إسناد الطلب
  await orderProvider.assignOrderToDelivery(
    orderId: order.id,
    deliveryUserId: userId,
    deliveryUserName: deliveryUser.name,
  );
} else {
  print('لا يمكن إسناد الطلب - المستخدم غير نشط');
}
```

---

## 📞 الدعم والمساعدة

لأي استفسارات أو مشاكل تقنية، يرجى مراجعة:
- `IMPLEMENTATION_SUMMARY.md` - ملخص التنفيذ
- ملفات الكود المصدري المعلقة جيداً
- التعليقات في كل فئة ودالة

---

**آخر تحديث:** January 18, 2026  
**الإصدار:** 1.0.0  
**الحالة:** ✅ جاهز للاستخدام
