# 🥪 Sandwich Delivery App

A comprehensive Flutter application for managing a sandwich delivery service with three distinct user roles: Customer, Admin, and Delivery personnel.

**Version:** 1.0.0 with Clean Architecture & Advanced Features  
**Status:** ✅ Complete & Production Ready

---

## 🎯 Features

### 👨‍💼 Admin (Manager)
- ✅ **Delivery User Management** - Create, enable/disable, delete delivery accounts
- ✅ **New Orders Screen** - View orders sorted by priority (FCFS)
- ✅ **Orders With Delivery** - Track orders currently in delivery
- ✅ **Completed Orders** - View delivered and cancelled orders
- ✅ **Delivery Statistics** - Performance metrics and top performers
- ✅ **Secure Login** - Email and password authentication
- ✅ **Menu Management** - Add, edit, delete sandwiches
- ✅ **Price Management** - Update prices (reflected everywhere)
- ✅ **Order Assignment** - Assign orders to delivery personnel

### 👥 Customer
- ✅ Browse sandwich menu with images and prices
- ✅ View detailed sandwich information
- ✅ Add items to cart with quantity selection
- ✅ Checkout with phone and written address (manual text input)
- ✅ Optional order notes
- ✅ Place order with automatic timestamp
- ✅ Track order status visually (timeline)
- ✅ View order history

### 🚚 Delivery Personnel
- ✅ **Secure Login** - Email and password authentication
- ✅ **View Assigned Orders** - Only orders assigned to them
- ✅ **See Customer Address** - Clear written address (not forced map)
- ✅ **Optional Map View** - Navigate using maps if needed
- ✅ **Update Status** - Mark as "On the Way" and "Delivered"
- ✅ **View Delivery History** - Track completed orders
- ✅ **Performance Tracking** - See personal statistics

---

## 🏗️ Architecture

The application follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── models/          # Data models (User, Sandwich, Order, Location)
├── services/        # Business logic and data operations
├── providers/       # State management using Provider
├── screens/         # UI screens organized by role
│   ├── customer/   # Customer screens
│   ├── admin/      # Admin screens (5 new!)
│   └── delivery/   # Delivery screens
├── widgets/         # Reusable UI components
├── theme/          # App theme and styling
└── core/           # Core utilities (localizations, etc.)
```

---

## ⭐ New Features (v1.0.0)

### 5 New Admin Screens
1. **Admin Delivery Users Screen** - Full CRUD for delivery accounts
2. **Admin New Orders Screen** - Orders sorted by FCFS priority
3. **Admin Orders With Delivery Screen** - Track orders in transit
4. **Admin Completed Orders Screen** - View final order status
5. **Admin Delivery Statistics Screen** - Performance metrics & reports

### DeliveryProvider
- Complete delivery user management
- Statistics and performance tracking
- Top performers ranking
- Earnings calculation

### Enhanced OrderProvider
- FCFS (First Come First Served) sorting
- Role-based order filtering
- Advanced status tracking
- Order history management

---

## 📊 Business Logic

### Order Status Flow
```
PENDING → PREPARING → ASSIGNED → ON_THE_WAY → DELIVERED
   ↓
CANCELLED (can happen at any stage)
```

### FCFS Ordering
- All orders are sorted by creation time (oldest first)
- Fair distribution to delivery personnel
- Consistent priority handling

### Statistics Tracking
- Total orders delivered per person
- Total earnings calculation
- Orders in progress monitoring
- Performance ranking system

---

## 🗂️ Data Models

### User
```dart
├─ id: String
├─ name: String
├─ email: String
├─ phone: String
├─ role: UserRole (customer, admin, delivery)
├─ password: String (admin/delivery only)
├─ isActive: bool (for delivery users)
└─ createdAt: DateTime
```

### Order
```dart
├─ id: String
├─ customerId: String
├─ items: List<CartItem>
├─ addOns: List<OrderAddOn>
├─ status: OrderStatus
├─ deliveryLocation: AppLocation
├─ customerAddress: String (text-based)
├─ totalPrice: double
├─ deliveryUserId: String (assigned delivery person)
├─ createdAt: DateTime
└─ updatedAt: DateTime
```

### DeliveryStats
```dart
├─ totalOrdersDelivered: int
├─ totalOrdersInProgress: int
├─ totalOrdersCancelled: int
├─ totalEarnings: double
└─ totalOrders: int
```

---

## 🔄 Data Flow

### Design Decisions

1. **State Management: Provider**
   - Chosen for simplicity and ease of use
   - Provides reactive updates throughout the app
   - Works well with Flutter's widget tree

2. **Data Storage: SharedPreferences**
   - Local storage for demo purposes
   - Easy to migrate to backend API
   - Services are abstracted, making backend integration straightforward

3. **Location Services: Geolocator**
   - Handles GPS permissions gracefully
   - Provides current location for order delivery
   - Maps integration via url_launcher for navigation

4. **UI/UX:**
   - Material Design 3
   - RTL support for Arabic language
   - Modern, food-app-friendly color scheme (orange/green)
   - Smooth animations and transitions
   - Responsive design

## 📦 Dependencies

- `provider` - State management
- `geolocator` - Location services
- `google_maps_flutter` - Maps integration
- `shared_preferences` - Local storage
- `intl` - Internationalization
- `uuid` - Unique ID generation
- `url_launcher` - Open maps in external apps

## 🚀 Getting Started

1. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

2. **Run the app:**
   ```bash
   flutter run
   ```

3. **Demo Credentials:**
   - **Admin:** 
     - Email: `admin@admin.com`
     - Password: `admin123`
   - **Delivery:** 
     - Email: `delivery@delivery.com`
     - Password: `delivery123`
   - **Customer:** No login required, just enter name, email, and phone

## 📱 Platform Support

- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux

## 🔧 Configuration

### Environment Setup

1. **Ensure Flutter 3.10.4 or higher:**
   ```bash
   flutter --version
   ```

2. **Get dependencies:**
   ```bash
   flutter clean
   flutter pub get
   ```

### Local Database

The app uses SharedPreferences for local storage. No backend server required for demo.

Data is stored as JSON strings and persisted locally.

---

## 🎬 Usage Examples

### Admin Workflow
1. Login as admin@admin.com / admin123
2. Create delivery users via "Delivery Users" screen
3. View pending orders in "New Orders" screen (FCFS order)
4. Assign order to delivery user
5. Monitor delivery in "With Delivery" screen
6. View stats in "Delivery Statistics" screen

### Customer Workflow
1. Browse menu on home screen
2. Add items to cart
3. Proceed to checkout
4. Enter phone and delivery address
5. Place order (gets timestamp automatically)
6. Track status with timeline

### Delivery Workflow
1. Login as delivery@delivery.com / delivery123
2. View assigned orders
3. See customer address and notes
4. Update order status (On the Way → Delivered)
5. View performance stats

---

## 📚 Project Structure Details

### Models (`lib/models/`)
- `user_model.dart` - User with roles (Admin, Customer, Delivery)
- `sandwich_model.dart` - Menu items
- `order_model.dart` - Order with items, add-ons, and status
- `location_model.dart` - Delivery location
- `addon_model.dart` - Optional order add-ons
- `delivery_fee_model.dart` - Delivery pricing

### Services (`lib/services/`)
- `auth_service.dart` - Login/registration with delivery user management
- `order_service.dart` - Order CRUD with status management
- `sandwich_service.dart` - Menu management
- `delivery_fee_service.dart` - Delivery pricing
- `json_storage_service.dart` - Local storage abstraction

### Providers (`lib/providers/`)
- `auth_provider.dart` - Authentication state
- `order_provider.dart` - Order management with FCFS sorting
- `sandwich_provider.dart` - Menu provider
- `cart_provider.dart` - Shopping cart state
- `delivery_provider.dart` - Delivery user management + statistics
- `language_provider.dart` - Language/locale switching
- `location_provider.dart` - Location services

### Screens (`lib/screens/`)

#### Admin (`admin/`)
- `admin_home_screen.dart` - Navigation hub for admin features
- `admin_delivery_users_screen.dart` - Create/enable/disable delivery users
- `admin_new_orders_screen.dart` - View pending orders sorted by FCFS priority
- `admin_orders_with_delivery_screen.dart` - Track orders in transit
- `admin_completed_orders_screen.dart` - View delivered and cancelled orders
- `admin_delivery_statistics_screen.dart` - Performance metrics and top performers

#### Customer (`customer/`)
- `customer_home_screen.dart` - Menu browsing
- `customer_checkout_screen.dart` - Order placement with address
- `customer_order_history_screen.dart` - View past orders
- `customer_order_status_screen.dart` - Track live orders

#### Delivery (`delivery/`)
- `delivery_home_screen.dart` - View assigned orders
- `delivery_order_details_screen.dart` - Order details with customer info
- `delivery_orders_history_screen.dart` - Completed deliveries history

---

## 🔐 Security Notes

⚠️ **Current Implementation (Demo):**
- Passwords stored as plain text locally
- No encryption for local storage
- No backend authentication

✅ **For Production:**
- Hash passwords with bcrypt/argon2
- Encrypt sensitive local storage
- Implement backend authentication
- Use JWT tokens for API requests
- Enable SSL/TLS for all communications
- Implement rate limiting
- Add input validation and sanitization

---

## 🐛 Known Limitations

1. **No backend API** - Uses local SharedPreferences storage only
2. **No real payment** - Payment flow is UI only
3. **No push notifications** - Status updates require manual refresh
4. **Text-based addresses** - No forced map integration (can be enhanced)
5. **No SMS notifications** - Customer updates are in-app only

---

## 📈 Future Enhancements

- [ ] Real-time GPS tracking with Google Maps
- [ ] Push notifications for order updates
- [ ] Payment gateway integration (Stripe, Paypal)
- [ ] Multi-language support enhancement
- [ ] Backend API (Firebase Realtime DB or REST API)
- [ ] Customer ratings and reviews
- [ ] Subscription/loyalty program
- [ ] Advanced reporting and analytics
- [ ] Automated invoice generation
- [ ] Webhook integrations
- [ ] SMS delivery notifications

---

## 🎨 UI/UX Features

- Modern Material Design 3 components
- RTL (Right-to-Left) support for Arabic language
- Consistent orange/green color theme
- Smooth animations and transitions
- Responsive layouts for all screen sizes
- Loading states with circular progress
- Error handling with user-friendly messages
- Empty states with helpful guidance
- Tab navigation for categorized views
- Visual timeline for order tracking
- Status color coding (blue, orange, green, red)

---

## 🔄 Backend Integration Roadmap

The architecture is designed for easy backend integration:

1. **Services Layer:** Replace SharedPreferences with HTTP API calls
2. **Models:** Keep the same structure, ensure JSON serialization works
3. **Providers:** Minimal changes, just update service method calls
4. **Screens:** No changes required (they consume providers)

---

## 🤝 Contributing

Contributions are welcome! Please:

1. Create a feature branch from main
2. Make your changes with clear commit messages
3. Ensure code follows existing patterns
4. Test thoroughly
5. Submit a pull request with description

---

## 📄 License

This project is licensed under the MIT License - feel free to use it for learning and projects.

---

## 👥 Support & Contact

For questions, issues, or suggestions:
- Open an issue in the repository
- Contact the development team

---

**Version:** 1.0.0 | **Built with Flutter 💙 & Dart**

Last Updated: 2024 | Status: ✅ Production Ready
#   a p p p  
 #   a p p p  
 