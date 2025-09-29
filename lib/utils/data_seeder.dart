import 'package:uuid/uuid.dart';
import '../models/user.dart';
import '../models/item.dart';
import '../models/branch.dart';
import '../models/purchase_order.dart';
import '../utils/database_helper.dart';

class DataSeeder {
  static Future<void> seedData() async {
    try {
      // Check if data already exists
      final existingUsers = await DatabaseHelper.instance.getAllUsers();
      if (existingUsers.isNotEmpty) {
        return; // Data already seeded
      }

      // Seed Branches
      final branches = [
        Branch(
          id: const Uuid().v4(),
          name: 'Main Branch',
          address: '123 Main Street, City Center',
          phone: '+1-555-0101',
          email: 'main@company.com',
          createdAt: DateTime.now(),
        ),
        Branch(
          id: const Uuid().v4(),
          name: 'North Branch',
          address: '456 North Avenue, North District',
          phone: '+1-555-0102',
          email: 'north@company.com',
          createdAt: DateTime.now(),
        ),
        Branch(
          id: const Uuid().v4(),
          name: 'South Branch',
          address: '789 South Boulevard, South District',
          phone: '+1-555-0103',
          email: 'south@company.com',
          createdAt: DateTime.now(),
        ),
      ];

      for (final branch in branches) {
        await DatabaseHelper.instance.insertBranch(branch);
      }

      // Seed Users
      final users = [
        User(
          id: const Uuid().v4(),
          name: 'Admin User',
          email: 'admin@company.com',
          role: 'admin',
          branch: 'main',
          createdAt: DateTime.now(),
        ),
        User(
          id: const Uuid().v4(),
          name: 'John Chef',
          email: 'chef@company.com',
          role: 'chief',
          branch: 'main',
          createdAt: DateTime.now(),
        ),
        User(
          id: const Uuid().v4(),
          name: 'Jane Warehouse',
          email: 'warehouse@company.com',
          role: 'warehouse',
          branch: 'main',
          createdAt: DateTime.now(),
        ),
        User(
          id: const Uuid().v4(),
          name: 'Bob Control',
          email: 'control@company.com',
          role: 'control',
          branch: 'main',
          createdAt: DateTime.now(),
        ),
        User(
          id: const Uuid().v4(),
          name: 'Alice Staff',
          email: 'staff@company.com',
          role: 'staff',
          branch: 'main',
          createdAt: DateTime.now(),
        ),
        User(
          id: const Uuid().v4(),
          name: 'Mike Supervisor',
          email: 'supervisor@company.com',
          role: 'supervisor',
          branch: 'main',
          createdAt: DateTime.now(),
        ),
        User(
          id: const Uuid().v4(),
          name: 'Sarah Purchase',
          email: 'purchase@company.com',
          role: 'purchase',
          branch: 'main',
          createdAt: DateTime.now(),
        ),
      ];

      for (final user in users) {
        await DatabaseHelper.instance.insertUser(user);
      }

      // Seed Items
      final items = [
        // Fish Items
        Item(
          id: const Uuid().v4(),
          name: 'Salmon Fillet',
          itemClass: 'A',
          standardPrice: 25.99,
          category: 'fish',
          createdAt: DateTime.now(),
        ),
        Item(
          id: const Uuid().v4(),
          name: 'Tuna Steak',
          itemClass: 'A',
          standardPrice: 22.50,
          category: 'fish',
          createdAt: DateTime.now(),
        ),
        Item(
          id: const Uuid().v4(),
          name: 'Cod Fillet',
          itemClass: 'B',
          standardPrice: 18.75,
          category: 'fish',
          createdAt: DateTime.now(),
        ),
        Item(
          id: const Uuid().v4(),
          name: 'Shrimp',
          itemClass: 'A',
          standardPrice: 32.00,
          category: 'fish',
          createdAt: DateTime.now(),
        ),
        Item(
          id: const Uuid().v4(),
          name: 'Lobster',
          itemClass: 'A',
          standardPrice: 45.99,
          category: 'fish',
          createdAt: DateTime.now(),
        ),
        // Raw Material Items
        Item(
          id: const Uuid().v4(),
          name: 'Rice',
          itemClass: 'C',
          standardPrice: 2.50,
          category: 'rawMaterial',
          createdAt: DateTime.now(),
        ),
        Item(
          id: const Uuid().v4(),
          name: 'Wheat Flour',
          itemClass: 'C',
          standardPrice: 1.99,
          category: 'rawMaterial',
          createdAt: DateTime.now(),
        ),
        Item(
          id: const Uuid().v4(),
          name: 'Olive Oil',
          itemClass: 'B',
          standardPrice: 12.99,
          category: 'rawMaterial',
          createdAt: DateTime.now(),
        ),
        Item(
          id: const Uuid().v4(),
          name: 'Salt',
          itemClass: 'D',
          standardPrice: 0.99,
          category: 'rawMaterial',
          createdAt: DateTime.now(),
        ),
        Item(
          id: const Uuid().v4(),
          name: 'Black Pepper',
          itemClass: 'B',
          standardPrice: 8.50,
          category: 'rawMaterial',
          createdAt: DateTime.now(),
        ),
      ];

      for (final item in items) {
        await DatabaseHelper.instance.insertItem(item);
      }

      // Seed Sample Purchase Orders
      final fishItems = items.where((item) => item.category == 'fish').toList();
      final rawMaterialItems = items.where((item) => item.category == 'rawMaterial').toList();

      // Fish POs
      for (int i = 0; i < 3; i++) {
        final item = fishItems[i % fishItems.length];
        final po = PurchaseOrder(
          id: const Uuid().v4(),
          itemId: item.id,
          item: item,
          itemClass: item.itemClass,
          standardPrice: item.standardPrice,
          lastPOQuantities: 10.0 + (i * 5),
          lastPrice: item.standardPrice * (0.9 + (i * 0.1)),
          consumedQuantities: 5.0 + (i * 2),
          availableQuantities: 15.0 - (i * 3),
          poQuantities: 20.0 + (i * 5),
          currentPrice: item.standardPrice * (1.0 + (i * 0.05)),
          total: (20.0 + (i * 5)) * (item.standardPrice * (1.0 + (i * 0.05))),
          status: i == 0 ? POStatus.draft : (i == 1 ? POStatus.pendingApproval : POStatus.approved),
          createdBy: users[4].id, // Staff user
          branch: 'main',
          createdAt: DateTime.now().subtract(Duration(days: i)),
          priceVariance: PriceVariance(
            standardPrice: item.standardPrice,
            currentPrice: item.standardPrice * (1.0 + (i * 0.05)),
          ),
        );
        await DatabaseHelper.instance.insertPurchaseOrder(po);
      }

      // Raw Material POs
      for (int i = 0; i < 3; i++) {
        final item = rawMaterialItems[i % rawMaterialItems.length];
        final po = PurchaseOrder(
          id: const Uuid().v4(),
          itemId: item.id,
          item: item,
          itemClass: item.itemClass,
          standardPrice: item.standardPrice,
          lastPOQuantities: 50.0 + (i * 25),
          lastPrice: item.standardPrice * (0.95 + (i * 0.05)),
          consumedQuantities: 30.0 + (i * 10),
          availableQuantities: 100.0 - (i * 20),
          poQuantities: 75.0 + (i * 25),
          currentPrice: item.standardPrice * (0.98 + (i * 0.02)),
          total: (75.0 + (i * 25)) * (item.standardPrice * (0.98 + (i * 0.02))),
          status: i == 0 ? POStatus.draft : (i == 1 ? POStatus.pendingApproval : POStatus.approved),
          createdBy: users[4].id, // Staff user
          branch: 'main',
          createdAt: DateTime.now().subtract(Duration(days: i + 1)),
          priceVariance: PriceVariance(
            standardPrice: item.standardPrice,
            currentPrice: item.standardPrice * (0.98 + (i * 0.02)),
          ),
        );
        await DatabaseHelper.instance.insertPurchaseOrder(po);
      }

      print('Data seeded successfully!');
    } catch (e) {
      print('Error seeding data: $e');
    }
  }
}
