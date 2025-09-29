import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/item.dart';
import '../models/purchase_order.dart';
import '../models/branch.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('purchase_order.db');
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

  Future _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        role TEXT NOT NULL,
        branch TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Branches table
    await db.execute('''
      CREATE TABLE branches (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        address TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Items table
    await db.execute('''
      CREATE TABLE items (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        itemClass TEXT NOT NULL,
        standardPrice REAL NOT NULL,
        category TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Purchase Orders table
    await db.execute('''
      CREATE TABLE purchase_orders (
        id TEXT PRIMARY KEY,
        itemId TEXT NOT NULL,
        itemClass TEXT NOT NULL,
        standardPrice REAL NOT NULL,
        lastPOQuantities REAL NOT NULL,
        lastPrice REAL NOT NULL,
        consumedQuantities REAL NOT NULL,
        availableQuantities REAL NOT NULL,
        poQuantities REAL NOT NULL,
        currentPrice REAL NOT NULL,
        total REAL NOT NULL,
        status TEXT NOT NULL,
        createdBy TEXT NOT NULL,
        branch TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        FOREIGN KEY (itemId) REFERENCES items (id),
        FOREIGN KEY (createdBy) REFERENCES users (id)
      )
    ''');

    // PO Approvals table
    await db.execute('''
      CREATE TABLE po_approvals (
        id TEXT PRIMARY KEY,
        poId TEXT NOT NULL,
        approvedBy TEXT NOT NULL,
        role TEXT NOT NULL,
        approvedAt TEXT NOT NULL,
        comment TEXT,
        FOREIGN KEY (poId) REFERENCES purchase_orders (id),
        FOREIGN KEY (approvedBy) REFERENCES users (id)
      )
    ''');

    // PO Comments table
    await db.execute('''
      CREATE TABLE po_comments (
        id TEXT PRIMARY KEY,
        poId TEXT NOT NULL,
        userId TEXT NOT NULL,
        userName TEXT NOT NULL,
        comment TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (poId) REFERENCES purchase_orders (id),
        FOREIGN KEY (userId) REFERENCES users (id)
      )
    ''');

    // Notifications table
    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        type TEXT NOT NULL,
        data TEXT,
        isRead INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users (id)
      )
    ''');
  }

  // User operations
  Future<String> insertUser(User user) async {
    final db = await database;
    await db.insert('users', user.toJson());
    return user.id;
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users');
    return List.generate(maps.length, (i) => User.fromJson(maps[i]));
  }

  Future<User?> getUserById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return User.fromJson(maps.first);
    }
    return null;
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (maps.isNotEmpty) {
      return User.fromJson(maps.first);
    }
    return null;
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toJson(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(String id) async {
    final db = await database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Branch operations
  Future<String> insertBranch(Branch branch) async {
    final db = await database;
    await db.insert('branches', branch.toJson());
    return branch.id;
  }

  Future<List<Branch>> getAllBranches() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('branches');
    return List.generate(maps.length, (i) => Branch.fromJson(maps[i]));
  }

  Future<Branch?> getBranchById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'branches',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Branch.fromJson(maps.first);
    }
    return null;
  }

  Future<int> updateBranch(Branch branch) async {
    final db = await database;
    return await db.update(
      'branches',
      branch.toJson(),
      where: 'id = ?',
      whereArgs: [branch.id],
    );
  }

  Future<int> deleteBranch(String id) async {
    final db = await database;
    return await db.delete(
      'branches',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Item operations
  Future<String> insertItem(Item item) async {
    final db = await database;
    await db.insert('items', item.toJson());
    return item.id;
  }

  Future<List<Item>> getAllItems() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('items');
    return List.generate(maps.length, (i) => Item.fromJson(maps[i]));
  }

  Future<List<Item>> getItemsByCategory(String category) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      where: 'category = ? AND isActive = 1',
      whereArgs: [category],
    );
    return List.generate(maps.length, (i) => Item.fromJson(maps[i]));
  }

  Future<Item?> getItemById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'items',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Item.fromJson(maps.first);
    }
    return null;
  }

  Future<int> updateItem(Item item) async {
    final db = await database;
    return await db.update(
      'items',
      item.toJson(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(String id) async {
    final db = await database;
    return await db.delete(
      'items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Purchase Order operations
  Future<String> insertPurchaseOrder(PurchaseOrder po) async {
    final db = await database;
    await db.insert('purchase_orders', po.toJson());
    return po.id;
  }

  Future<List<PurchaseOrder>> getAllPurchaseOrders() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('purchase_orders');
    return List.generate(maps.length, (i) => PurchaseOrder.fromJson(maps[i]));
  }

  Future<List<PurchaseOrder>> getPurchaseOrdersByStatus(String status) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'purchase_orders',
      where: 'status = ?',
      whereArgs: [status],
    );
    return List.generate(maps.length, (i) => PurchaseOrder.fromJson(maps[i]));
  }

  Future<List<PurchaseOrder>> getPurchaseOrdersByUser(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'purchase_orders',
      where: 'createdBy = ?',
      whereArgs: [userId],
    );
    return List.generate(maps.length, (i) => PurchaseOrder.fromJson(maps[i]));
  }

  Future<PurchaseOrder?> getPurchaseOrderById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'purchase_orders',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return PurchaseOrder.fromJson(maps.first);
    }
    return null;
  }

  Future<int> updatePurchaseOrder(PurchaseOrder po) async {
    final db = await database;
    return await db.update(
      'purchase_orders',
      po.toJson(),
      where: 'id = ?',
      whereArgs: [po.id],
    );
  }

  Future<int> deletePurchaseOrder(String id) async {
    final db = await database;
    return await db.delete(
      'purchase_orders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Close database
  Future close() async {
    final db = await database;
    db.close();
  }
}
