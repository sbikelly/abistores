# 📱 AbiStores - Mobile eCommerce App with AI Chatbot

A Flutter-based mobile eCommerce application featuring a customer service chatbot powered by the Gemini API. The app uses SQLite for local data storage and provides a complete offline-capable shopping experience.

## 🎯 Features

- **Product Catalog**: Browse products with search and category filtering
- **Product Details**: View detailed product information with images, prices, and descriptions
- **AI Chatbot**: Customer support powered by Gemini API for product inquiries
- **Local Storage**: SQLite database for offline product data
- **Modern UI**: Clean, Material Design 3 interface with responsive layout

## 🛠️ Tech Stack

- **Flutter**: UI framework and app logic
- **SQLite**: Local database storage (`sqflite` package)
- **Gemini API**: AI-powered chatbot responses
- **Provider**: State management
- **HTTP**: API communication

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  sqflite: ^2.3.0
  path: ^1.8.3
  http: ^1.1.0
  provider: ^6.1.1
  flutter_staggered_grid_view: ^0.7.0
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

## 📱 App Structure

```
lib/
├── models/
│   └── product.dart              # Product data model
├── database/
│   └── database_helper.dart       # SQLite database operations
├── services/
│   ├── gemini_service.dart       # Gemini API integration
│   └── sample_data_service.dart  # Sample data population
├── providers/
│   └── product_provider.dart      # State management
├── screens/
│   ├── product_catalog_screen.dart  # Main product listing
│   ├── product_detail_screen.dart   # Product details view
│   └── chatbot_screen.dart          # AI chatbot interface
└── main.dart                     # App entry point
```

## 🗄️ Database Schema

The app uses SQLite with the following product table structure:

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

## 🤖 Chatbot Features

The AI chatbot can:
- Answer general questions about the store
- Provide product information and recommendations
- Help with category-based product searches
- Assist with pricing and availability queries
- Offer customer support for common inquiries

## 📊 Sample Data

The app comes pre-loaded with sample products across multiple categories:
- **Electronics**: iPhones, Samsung phones, MacBooks
- **Fashion**: Nike shoes, Adidas sneakers, Levi's jeans
- **Home & Kitchen**: KitchenAid mixer, Instant Pot, Dyson vacuum
- **Books**: Classic literature titles

## 🔧 Development Notes

### Testing Mode
- The app runs in testing mode without authentication
- All data is stored locally using SQLite
- Gemini API integration is ready for production use
- Authentication and cloud sync can be added in future versions

### Key Features Implemented
- ✅ Product catalog with search and filtering
- ✅ Product detail views with comprehensive information
- ✅ SQLite database integration
- ✅ Gemini API chatbot integration
- ✅ Modern Material Design 3 UI
- ✅ State management with Provider
- ✅ Sample data population

## 🚧 Future Enhancements

- User authentication and profiles
- Shopping cart functionality
- Order management system
- Cloud data synchronization
- Push notifications
- Payment integration
- Product reviews and ratings
- Wishlist functionality

## 📝 License

This project is part of a final year academic project and is intended for educational purposes.

## 🤝 Contributing

This is a final year project. For questions or suggestions, please contact the development team.

---

**Built with ❤️ using Flutter and Gemini AI**