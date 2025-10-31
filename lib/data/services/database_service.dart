import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// SQLite Database Service
/// Manages all database operations for the app
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  /// Get or create database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize database and create tables
  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'app_catalog.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Create tables on first launch
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE cart_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER UNIQUE NOT NULL,
        product_title TEXT NOT NULL,
        product_description TEXT NOT NULL,
        product_price REAL NOT NULL,
        product_category TEXT NOT NULL,
        product_image TEXT NOT NULL,
        product_rating REAL NOT NULL,
        product_rating_count INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Version 1 is the initial version, add migration logic here if needed in future
    if (oldVersion < newVersion) {
      // Add migration logic here
    }
  }

  /// Insert or update a cart item
  Future<int> insertOrUpdateCartItem(Map<String, dynamic> cartItem) async {
    final db = await database;
    return db.insert(
      'cart_items',
      cartItem,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get all cart items
  Future<List<Map<String, dynamic>>> getAllCartItems() async {
    final db = await database;
    return db.query('cart_items', orderBy: 'created_at DESC');
  }

  /// Get cart item by product ID
  Future<Map<String, dynamic>?> getCartItemByProductId(int productId) async {
    final db = await database;
    final result = await db.query(
      'cart_items',
      where: 'product_id = ?',
      whereArgs: [productId],
    );
    return result.isNotEmpty ? result.first : null;
  }

  /// Update cart item quantity
  Future<int> updateCartItemQuantity(int productId, int quantity) async {
    final db = await database;
    return db.update(
      'cart_items',
      {
        'quantity': quantity,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  /// Delete cart item
  Future<int> deleteCartItem(int productId) async {
    final db = await database;
    return db.delete(
      'cart_items',
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  /// Delete all cart items
  Future<int> deleteAllCartItems() async {
    final db = await database;
    return db.delete('cart_items');
  }

  /// Get cart count
  Future<int> getCartCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM cart_items',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Get total price of cart
  Future<double> getCartTotalPrice() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(product_price * quantity) as total FROM cart_items',
    );
    if (result.isNotEmpty && result.first['total'] != null) {
      return (result.first['total'] as num).toDouble();
    }
    return 0.0;
  }

  /// Close database
  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
  }

  /// Delete database (for debugging/reset)
  Future<void> resetDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'app_catalog.db');

    if (_database != null) {
      await _database!.close();
      _database = null;
    }

    // Delete the database file
    await deleteDatabase(path);
  }
}
