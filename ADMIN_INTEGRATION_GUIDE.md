# دليل دمج الشاشات الجديدة في Admin Home

## 📋 الشاشات الجديدة

سيتم إضافة الشاشات التالية في لوحة التحكم (Admin Home):

### 1️⃣ New Orders Screen
- 📁 `lib/screens/admin/admin_new_orders_screen.dart`
- 🎯 عرض الطلبات الجديدة بترتيب FCFS
- ✨ السماح بإسناد الطلبات لمستخدمي التوصيل

### 2️⃣ Orders With Delivery Screen
- 📁 `lib/screens/admin/admin_orders_with_delivery_screen.dart`
- 🚗 عرض الطلبات قيد التسليم
- 📍 تحديث حالة الطلبات في الطريق

### 3️⃣ Completed Orders Screen
- 📁 `lib/screens/admin/admin_completed_orders_screen.dart`
- ✅ عرض الطلبات المسلمة والملغاة

### 4️⃣ Delivery Users Management Screen
- 📁 `lib/screens/admin/admin_delivery_users_screen.dart`
- 👥 إدارة حسابات التوصيل
- ➕ إنشاء، تفعيل، تعطيل، حذف المستخدمين

### 5️⃣ Delivery Statistics Screen
- 📁 `lib/screens/admin/admin_delivery_statistics_screen.dart`
- 📊 عرض إحصائيات الأداء
- 🏆 ترتيب أفضل المؤديين

---

## 🔧 كيفية الدمج في Admin Home Screen

### 1. استيراد الشاشات

أضف المتضمنات التالية في أعلى ملف `admin_home_screen.dart`:

```dart
import '../admin/admin_new_orders_screen.dart';
import '../admin/admin_orders_with_delivery_screen.dart';
import '../admin/admin_completed_orders_screen.dart';
import '../admin/admin_delivery_users_screen.dart';
import '../admin/admin_delivery_statistics_screen.dart';
```

### 2. تحديث قائمة الملاحة

في قائمة الخيارات الرئيسية، أضف العناصر التالية:

```dart
// في القائمة الجانبية أو القائمة الرئيسية
ListTile(
  leading: const Icon(Icons.inbox_outlined),
  title: const Text('New Orders'),
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const AdminNewOrdersScreen(),
    ),
  ),
),

ListTile(
  leading: const Icon(Icons.local_shipping_outlined),
  title: const Text('Orders With Delivery'),
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const AdminOrdersWithDeliveryScreen(),
    ),
  ),
),

ListTile(
  leading: const Icon(Icons.done_all_outlined),
  title: const Text('Completed Orders'),
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const AdminCompletedOrdersScreen(),
    ),
  ),
),

ListTile(
  leading: const Icon(Icons.people_outline),
  title: const Text('Delivery Users'),
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const AdminDeliveryUsersScreen(),
    ),
  ),
),

ListTile(
  leading: const Icon(Icons.assessment_outlined),
  title: const Text('Delivery Statistics'),
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const AdminDeliveryStatisticsScreen(),
    ),
  ),
),
```

---

## 📱 تخطيط البطاقات (Cards) المقترح

```
┌─────────────────────────────────────┐
│   ADMIN DASHBOARD                   │
├─────────────────────────────────────┤
│                                     │
│  📊 Dashboard Stats                 │
│  ├─ Active Orders: 15              │
│  ├─ Pending Orders: 8              │
│  ├─ Delivery Users: 12             │
│  └─ Total Earnings: $2,450         │
│                                     │
├─────────────────────────────────────┤
│                                     │
│  📌 Orders Management               │
│  ├─ New Orders (8)                 │
│  ├─ With Delivery (5)              │
│  └─ Completed (42)                 │
│                                     │
├─────────────────────────────────────┤
│                                     │
│  👥 Delivery Management             │
│  ├─ Manage Users                   │
│  └─ View Statistics                │
│                                     │
├─────────────────────────────────────┤
│                                     │
│  ⚙️  Settings                       │
│  ├─ Sandwiches                     │
│  └─ Logout                         │
│                                     │
└─────────────────────────────────────┘
```

---

## 🎨 مثال على تطبيق Admin Home محدث

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/providers.dart';
import '../admin/admin_new_orders_screen.dart';
import '../admin/admin_orders_with_delivery_screen.dart';
import '../admin/admin_completed_orders_screen.dart';
import '../admin/admin_delivery_users_screen.dart';
import '../admin/admin_delivery_statistics_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<OrderProvider>().loadOrders();
      context.read<DeliveryProvider>().loadDeliveryUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/');
              }
            },
          ),
        ],
      ),
      body: Consumer2<OrderProvider, DeliveryProvider>(
        builder: (context, orderProvider, deliveryProvider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Dashboard Statistics
                _buildStatisticsSection(orderProvider, deliveryProvider),
                const SizedBox(height: 24),

                // Orders Management Section
                const Text(
                  'Orders Management',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildOrdersMenuGrid(context),
                const SizedBox(height: 24),

                // Delivery Management Section
                const Text(
                  'Delivery Management',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildDeliveryMenuGrid(context),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatisticsSection(
    OrderProvider orderProvider,
    DeliveryProvider deliveryProvider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dashboard Overview',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildStatCard(
              'Pending Orders',
              orderProvider.pendingOrders.length.toString(),
              Icons.pending_actions,
              Colors.blue,
            ),
            _buildStatCard(
              'Active Delivery',
              orderProvider.activeOrders.length.toString(),
              Icons.local_shipping,
              Colors.orange,
            ),
            _buildStatCard(
              'Delivery Users',
              deliveryProvider.activeDeliveryUsersCount.toString(),
              Icons.people,
              Colors.green,
            ),
            _buildStatCard(
              'Total Revenue',
              '\$${orderProvider.totalRevenue.toStringAsFixed(2)}',
              Icons.monetization_on,
              Colors.purple,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersMenuGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildMenuCard(
          context,
          icon: Icons.inbox_outlined,
          title: 'New Orders',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminNewOrdersScreen(),
            ),
          ),
        ),
        _buildMenuCard(
          context,
          icon: Icons.local_shipping_outlined,
          title: 'With Delivery',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminOrdersWithDeliveryScreen(),
            ),
          ),
        ),
        _buildMenuCard(
          context,
          icon: Icons.done_all_outlined,
          title: 'Completed',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminCompletedOrdersScreen(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryMenuGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildMenuCard(
          context,
          icon: Icons.people_outline,
          title: 'Manage Users',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminDeliveryUsersScreen(),
            ),
          ),
        ),
        _buildMenuCard(
          context,
          icon: Icons.assessment_outlined,
          title: 'Statistics',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminDeliveryStatisticsScreen(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## 🚀 الخطوات الإجمالية

1. ✅ نسخ الشاشات الخمس إلى مجلد `lib/screens/admin/`
2. ✅ استيراد الشاشات في `admin_home_screen.dart`
3. ✅ إضافة الملاحة والقوائم
4. ✅ اختبار جميع الشاشات
5. ✅ التأكد من التوافق مع DeliveryProvider و OrderProvider

---

## 🧪 الاختبار

للتأكد من عمل كل شيء بشكل صحيح:

1. **اختبر الملاحة**: تأكد من فتح كل شاشة بدون أخطاء
2. **اختبر البيانات**: تأكد من ظهور البيانات بشكل صحيح
3. **اختبر العمليات**: جرّب إنشاء/تعديل/حذف البيانات
4. **اختبر الأداء**: تأكد من سرعة التطبيق

---

**نسخة التوثيق:** 1.0.0  
**التاريخ:** January 18, 2026
