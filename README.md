# Product Catalog App

A production-ready Flutter application for browsing and managing a product catalog with shopping cart functionality. Built with clean architecture principles and state management using Riverpod.

## 🎯 Features

### Core Features (Required)
- ✅ **Product List** - Display products with images, names, and prices in a responsive grid
- ✅ **Product Details** - View detailed information about each product including description and ratings
- ✅ **Search** - Search products by title or category with real-time filtering
- ✅ **Loading/Error States** - Elegant loading indicators and error handling with retry options
- ✅ **State Management** - Complete state management using Riverpod

### Bonus Features
- ✅ **Pagination** - Navigate through products with previous/next page controls (12 products per page)
- ✅ **Shopping Cart** - Add/remove products and manage quantities with real-time totals
- ✅ **Local Storage** - Persist cart data using SharedPreferences (survives app restart)
- ✅ **Clean Architecture** - Separation of concerns with clear data, domain, and presentation layers

## 📦 Packages Used

| Package | Version | Purpose |
|---------|---------|---------|
| flutter_riverpod | ^2.4.0 | State management and dependency injection |
| Dio | ^1.1.0 | HTTP client for API requests |
| cached_network_image | ^3.3.0 | Image caching and lazy loading |
| sqflite | ^2.2.0 | Local persistent storage for cart |
| equatable | ^2.0.5 | Value equality comparison for models |
| cupertino_icons | ^1.0.8 | iOS-style icons |

## 📁 Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart      # API endpoints and constants
│   └── theme/
│       └── app_theme.dart           # Material Design theme configuration
├── data/
│   ├── models/
│   │   └── product_model.dart       # Product API model with JSON serialization
│   ├── repositories/
│   │   └── product_repository_impl.dart # Repository implementation
│   └── services/
│       ├── api_service.dart         # FakeStore API integration
│       └── local_storage_service.dart # SharedPreferences wrapper
├── domain/
│   ├── entities/
│   │   ├── product_entity.dart      # Product business entity
│   │   └── cart_item_entity.dart    # Cart item entity
│   └── repositories/
│       └── product_repository.dart  # Repository interface
├── presentation/
│   ├── providers/
│   │   ├── providers.dart           # Product and pagination providers
│   │   └── cart_provider.dart       # Cart state with persistence
│   ├── screens/
│   │   ├── product_list_screen.dart # Main product list & cart screens
│   │   └── product_detail_screen.dart # Product detail page
│   └── widgets/
│       └── product_card.dart        # Reusable product card widget
└── main.dart                         # App entry point
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.5.4)
- Dart SDK (included with Flutter)

### Installation

1. **Clone or extract the project**
   ```bash
   cd app_catalog
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Running on Specific Platforms

```bash
# iOS (macOS only)
flutter run -d iPhone

# Android
flutter run -d android-device-id

# Web
flutter run -d chrome

```
