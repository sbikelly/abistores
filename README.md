# 🛒 AbiStores - Complete E-commerce Platform with AI Assistant

A comprehensive Flutter-based e-commerce application featuring a complete shopping experience, admin dashboard, and AI-powered customer support chatbot. Built with modern Flutter architecture, SQLite database, and Gemini AI integration.

## 🎯 Key Features

### 🛍️ Customer Features
- **Product Catalog**: Browse products with advanced search and category filtering
- **Shopping Cart**: Add, remove, and manage items with quantity controls
- **Order Management**: Complete checkout process with order tracking
- **Order History**: View past orders and track current shipments
- **AI Chatbot**: Intelligent customer support powered by Gemini API
- **Responsive Design**: Optimized for mobile and web platforms

### 👨‍💼 Admin Features
- **Product Management**: Add, edit, delete products with image upload
- **Order Management**: Process orders, update status, add tracking numbers
- **Category Management**: Dynamic category creation and management
- **Analytics Dashboard**: Sales insights and order statistics
- **Image Upload**: Base64 encoding with size limits (2MB max, 1024px max dimension)
- **Dynamic Categories**: Categories loaded from database, not hardcoded

### 🤖 AI Assistant Features
- **Intelligent Responses**: Context-aware product recommendations
- **Scenario Detection**: Handles different customer interaction types
- **Product Search**: Natural language product discovery
- **Customer Support**: Comprehensive FAQ and support responses
- **Enhanced Prompts**: Detailed persona and conversation guidelines

## 🛠️ Tech Stack

- **Flutter**: Cross-platform UI framework
- **SQLite**: Local database storage (`sqflite` package)
- **SharedPreferences**: Web platform data storage
- **Gemini API**: AI-powered chatbot responses
- **Provider**: State management
- **HTTP**: API communication
- **Image Picker**: Cross-platform image selection
- **UUID**: Order number generation

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  
  # Database
  sqflite: ^2.3.0
  sqflite_common_ffi: ^2.3.0
  path: ^1.8.3
  
  # Web database alternative
  shared_preferences: ^2.2.2
  
  # HTTP requests for Gemini API
  http: ^1.1.0
  
  # State management
  provider: ^6.1.1
  
  # UI components
  flutter_staggered_grid_view: ^0.7.0
  
  # Charts for analytics
  fl_chart: ^0.68.0
  
  # Image picker for product images
  image_picker: ^1.0.4
  
  # UUID generation for order numbers
  uuid: ^4.2.1
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.8.1 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- Gemini API key (for chatbot functionality)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd abistores
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Gemini API**
   - Open `lib/services/gemini_service.dart`
   - Replace `YOUR_GEMINI_API_KEY` with your actual Gemini API key
   - Get your API key from [Google AI Studio](https://makersuite.google.com/app/apikey)

4. **Run the app**
   ```bash
   flutter run
   ```

### Building for Production

1. **Build Android APK**
   ```bash
   flutter build apk --release
   ```

2. **Build for Web**
   ```bash
   flutter build web
   ```

3. **Install on device**
   ```bash
   flutter install
   ```

## 📱 App Structure

```
lib/
├── models/
│   ├── product.dart              # Product data model
│   ├── order.dart                # Order and OrderItem models
│   ├── cart_item.dart            # Shopping cart item model
│   └── admin_user.dart           # Admin user model
├── database/
│   ├── database_helper.dart      # SQLite database operations
│   └── web_database_helper.dart  # Web platform data storage
├── services/
│   ├── gemini_service.dart       # Enhanced Gemini API integration
│   ├── admin_auth_service.dart   # Admin authentication
│   └── sample_data_service.dart  # Sample data population
├── providers/
│   ├── product_provider.dart     # Product state management
│   └── order_provider.dart        # Order and cart state management
├── screens/
│   ├── customer/
│   │   ├── product_catalog_screen.dart  # Main product listing
│   │   ├── product_detail_screen.dart   # Product details with cart
│   │   ├── cart_screen.dart             # Shopping cart
│   │   ├── checkout_screen.dart         # Order checkout
│   │   ├── order_success_screen.dart    # Order confirmation
│   │   ├── order_history_screen.dart    # Customer order history
│   │   ├── order_tracking_screen.dart   # Order tracking
│   │   └── chatbot_screen.dart          # AI chatbot interface
│   └── admin/
│       ├── admin_login_screen.dart      # Admin authentication
│       ├── admin_dashboard_screen.dart  # Admin main dashboard
│       ├── product_management_screen.dart # Product CRUD operations
│       ├── category_management_screen.dart # Category management
│       ├── order_management_screen.dart  # Order processing
│       └── analytics_screen.dart        # Sales analytics
└── main.dart                     # App entry point
```

## 🗄️ Database Schema

The app uses SQLite with comprehensive table structures:

### Products Table
```sql
CREATE TABLE products(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  price REAL NOT NULL,
  category TEXT NOT NULL,
  image_url TEXT NOT NULL,
  stock INTEGER NOT NULL,
  rating REAL NOT NULL,
  review_count INTEGER NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);
```

### Cart Table
```sql
CREATE TABLE cart(
  product_id INTEGER PRIMARY KEY,
  product_name TEXT NOT NULL,
  product_image_url TEXT NOT NULL,
  unit_price REAL NOT NULL,
  quantity INTEGER NOT NULL,
  category TEXT NOT NULL
);
```

### Orders Table
```sql
CREATE TABLE orders(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  order_number TEXT NOT NULL UNIQUE,
  customer_name TEXT NOT NULL,
  customer_email TEXT NOT NULL,
  customer_phone TEXT NOT NULL,
  shipping_address TEXT NOT NULL,
  city TEXT NOT NULL,
  state TEXT NOT NULL,
  zip_code TEXT NOT NULL,
  country TEXT NOT NULL,
  subtotal REAL NOT NULL,
  shipping_cost REAL NOT NULL,
  tax REAL NOT NULL,
  total REAL NOT NULL,
  status TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT,
  notes TEXT,
  tracking_number TEXT
);
```

### Order Items Table
```sql
CREATE TABLE order_items(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  order_id INTEGER NOT NULL,
  product_id INTEGER NOT NULL,
  product_name TEXT NOT NULL,
  product_image_url TEXT NOT NULL,
  unit_price REAL NOT NULL,
  quantity INTEGER NOT NULL,
  total_price REAL NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
);
```

## 🤖 Enhanced AI Assistant

The AI chatbot features:

- **Intelligent Persona**: "Abi" - friendly, knowledgeable, and empathetic
- **Scenario Detection**: Automatically handles different customer interaction types
- **Product Recommendations**: Context-aware suggestions based on customer needs
- **Natural Language Search**: Understands complex product queries
- **Customer Support**: Comprehensive FAQ and troubleshooting assistance
- **Enhanced Prompts**: Detailed conversation guidelines and knowledge base

## 📊 Order Management System

### Customer Features
- **Shopping Cart**: Add/remove items with quantity controls
- **Checkout Process**: Complete order placement with customer details
- **Order Tracking**: Real-time status updates with tracking numbers
- **Order History**: View all past orders with detailed information
- **Status Notifications**: Visual indicators for order progress

### Admin Features
- **Order Processing**: View and manage all customer orders
- **Status Updates**: Change order status (Pending → Processing → Shipped → Delivered)
- **Tracking Numbers**: Add tracking information for shipped orders
- **Order Analytics**: Statistics and insights for business decisions
- **Filtering**: Filter orders by status, date, or customer

## 🖼️ Image Management

### Advanced Image Upload System
- **Base64 Encoding**: Secure image storage and transmission
- **Size Limits**: Maximum 2MB file size enforcement
- **Dimension Limits**: Maximum 1024px width/height with automatic resizing
- **Quality Optimization**: 85% image quality for optimal file size
- **Cross-Platform**: Works on both mobile and web platforms

### Upload Options
- **Mobile**: Native gallery picker with camera access
- **Web**: File input handling for web browsers
- **URL Support**: Load images from external URLs
- **Preview**: Real-time image preview before saving

## 🎨 UI/UX Features

### Modern Design
- **Material Design 3**: Latest Material Design guidelines
- **Responsive Layout**: Adapts to different screen sizes
- **Dark/Light Theme**: Automatic theme switching
- **Smooth Animations**: Fluid transitions and interactions
- **Accessibility**: Screen reader support and keyboard navigation

### User Experience
- **Intuitive Navigation**: Clear navigation patterns
- **Loading States**: Visual feedback during operations
- **Error Handling**: Graceful error messages and recovery
- **Form Validation**: Real-time validation with helpful messages
- **Success Feedback**: Confirmation messages for user actions

## 📱 Platform Support

### Mobile (Android/iOS)
- **Native Performance**: Optimized for mobile devices
- **Offline Capability**: Full functionality without internet
- **SQLite Database**: Fast local data storage
- **Image Picker**: Native camera and gallery access

### Web
- **Browser Compatibility**: Works in all modern browsers
- **SharedPreferences**: Web-optimized data storage
- **Responsive Design**: Adapts to different screen sizes
- **File Upload**: Web-compatible image upload

## 🔧 Development Features

### State Management
- **Provider Pattern**: Efficient state management
- **Reactive Updates**: Real-time UI updates
- **Error Handling**: Comprehensive error management
- **Loading States**: User-friendly loading indicators

### Database Operations
- **CRUD Operations**: Complete Create, Read, Update, Delete
- **Data Migration**: Schema versioning and updates
- **Cross-Platform**: Unified API for mobile and web
- **Performance**: Optimized queries and indexing

## 📊 Analytics & Reporting

### Admin Dashboard
- **Sales Analytics**: Revenue and order statistics
- **Product Performance**: Best-selling products and categories
- **Order Metrics**: Processing times and completion rates
- **Customer Insights**: Order patterns and preferences

### Visual Charts
- **Revenue Trends**: Time-based sales analysis
- **Category Distribution**: Product category performance
- **Order Status**: Current order pipeline status
- **Interactive Charts**: Drill-down capabilities

## 🚧 Future Enhancements

### Planned Features
- **User Authentication**: Customer accounts and profiles
- **Payment Integration**: Stripe, PayPal, and other payment methods
- **Push Notifications**: Order updates and promotions
- **Cloud Sync**: Real-time data synchronization
- **Multi-language**: Internationalization support
- **Advanced Analytics**: Machine learning insights
- **Inventory Management**: Stock level monitoring
- **Customer Reviews**: Product rating and review system

### Technical Improvements
- **Performance Optimization**: Faster loading and smoother animations
- **Security Enhancements**: Data encryption and secure authentication
- **API Integration**: Third-party service integrations
- **Testing Suite**: Comprehensive unit and integration tests
- **CI/CD Pipeline**: Automated build and deployment

## 📝 Installation Guide

For detailed installation instructions, see [INSTALLATION_GUIDE.md](INSTALLATION_GUIDE.md)

### Quick Start
1. Install Flutter SDK
2. Clone repository
3. Run `flutter pub get`
4. Configure Gemini API key
5. Run `flutter run`

### Building APK
```bash
flutter build apk --release
```

## 🎯 Key Achievements

✅ **Complete E-commerce Platform**: Full shopping experience from browsing to order completion  
✅ **Admin Dashboard**: Comprehensive management tools for business operations  
✅ **AI Integration**: Intelligent customer support with Gemini API  
✅ **Cross-Platform**: Seamless experience on mobile and web  
✅ **Image Management**: Advanced upload system with base64 encoding  
✅ **Order Management**: Complete order lifecycle management  
✅ **Dynamic Categories**: Database-driven category system  
✅ **Responsive Design**: Optimized for all screen sizes  
✅ **Offline Capability**: Full functionality without internet connection  
✅ **Modern Architecture**: Clean, maintainable, and scalable codebase  

## 📝 License

This project is part of a final year academic project and is intended for educational purposes.

## 🤝 Contributing

This is a final year project. For questions or suggestions, please contact the development team.

---

**Built with ❤️ using Flutter, SQLite, and Gemini AI**

*AbiStores - Your Complete E-commerce Solution*