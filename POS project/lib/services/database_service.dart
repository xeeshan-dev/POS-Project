import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction.dart';
import '../models/merchant.dart';
import '../models/product.dart';
import '../models/wallet.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('crypto_pos.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Merchants table
    await db.execute('''
      CREATE TABLE merchants (
        id TEXT PRIMARY KEY,
        email TEXT NOT NULL,
        businessName TEXT NOT NULL,
        walletAddress TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        twoFactorEnabled INTEGER DEFAULT 0
      )
    ''');

    // Transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        merchantId TEXT NOT NULL,
        amount REAL NOT NULL,
        currency TEXT NOT NULL,
        type TEXT NOT NULL,
        status TEXT NOT NULL,
        txHash TEXT,
        fromAddress TEXT,
        toAddress TEXT,
        createdAt TEXT NOT NULL,
        confirmedAt TEXT,
        productDetails TEXT,
        blockNumber INTEGER,
        FOREIGN KEY (merchantId) REFERENCES merchants (id)
      )
    ''');

    // Products table
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        currency TEXT NOT NULL,
        imageUrl TEXT,
        merchantId TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        isActive INTEGER DEFAULT 1,
        FOREIGN KEY (merchantId) REFERENCES merchants (id)
      )
    ''');

    // Wallets table
    await db.execute('''
      CREATE TABLE wallets (
        id TEXT PRIMARY KEY,
        address TEXT NOT NULL,
        merchantId TEXT NOT NULL,
        type TEXT NOT NULL,
        privateKey TEXT,
        balance REAL DEFAULT 0.0,
        network TEXT DEFAULT 'ethereum',
        isActive INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (merchantId) REFERENCES merchants (id)
      )
    ''');

    // Create indexes for better query performance
    await db.execute('CREATE INDEX idx_transactions_merchant ON transactions(merchantId)');
    await db.execute('CREATE INDEX idx_transactions_status ON transactions(status)');
    await db.execute('CREATE INDEX idx_products_merchant ON products(merchantId)');
    await db.execute('CREATE INDEX idx_wallets_merchant ON wallets(merchantId)');
  }

  // Transaction CRUD operations
  Future<int> insertTransaction(Transaction transaction) async {
    final db = await database;
    return await db.insert('transactions', transaction.toJson());
  }

  Future<List<Transaction>> getAllTransactions(String merchantId) async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'merchantId = ?',
      whereArgs: [merchantId],
      orderBy: 'createdAt DESC',
    );
    return result.map((json) => Transaction.fromJson(json)).toList();
  }

  Future<Transaction?> getTransactionById(String id) async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return Transaction.fromJson(result.first);
    }
    return null;
  }

  Future<int> updateTransaction(Transaction transaction) async {
    final db = await database;
    return await db.update(
      'transactions',
      transaction.toJson(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  // Merchant CRUD operations
  Future<int> insertMerchant(Merchant merchant) async {
    final db = await database;
    return await db.insert('merchants', merchant.toJson());
  }

  Future<Merchant?> getMerchantById(String id) async {
    final db = await database;
    final result = await db.query(
      'merchants',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return Merchant.fromJson(result.first);
    }
    return null;
  }

  Future<int> updateMerchant(Merchant merchant) async {
    final db = await database;
    return await db.update(
      'merchants',
      merchant.toJson(),
      where: 'id = ?',
      whereArgs: [merchant.id],
    );
  }

  // Product CRUD operations
  Future<int> insertProduct(Product product) async {
    final db = await database;
    return await db.insert('products', product.toJson());
  }

  Future<List<Product>> getAllProducts(String merchantId) async {
    final db = await database;
    final result = await db.query(
      'products',
      where: 'merchantId = ? AND isActive = 1',
      whereArgs: [merchantId],
      orderBy: 'name ASC',
    );
    return result.map((json) => Product.fromJson(json)).toList();
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;
    return await db.update(
      'products',
      product.toJson(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(String id) async {
    final db = await database;
    return await db.update(
      'products',
      {'isActive': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Wallet CRUD operations
  Future<int> insertWallet(Wallet wallet) async {
    final db = await database;
    return await db.insert('wallets', wallet.toJson());
  }

  Future<List<Wallet>> getAllWallets(String merchantId) async {
    final db = await database;
    final result = await db.query(
      'wallets',
      where: 'merchantId = ? AND isActive = 1',
      whereArgs: [merchantId],
    );
    return result.map((json) => Wallet.fromJson(json)).toList();
  }

  Future<int> updateWallet(Wallet wallet) async {
    final db = await database;
    return await db.update(
      'wallets',
      wallet.toJson(),
      where: 'id = ?',
      whereArgs: [wallet.id],
    );
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
