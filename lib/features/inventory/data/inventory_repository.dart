import 'package:isar/isar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/local_database.dart';
import 'product_model.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return InventoryRepository(isar);
});

class InventoryRepository {
  final Isar _isar;

  InventoryRepository(this._isar);

  // 1. Get all active products that aren't marked for deletion
  Stream<List<Product>> watchActiveProducts() {
    return _isar.products
        .where()
        .isDeletedEqualTo(false)
        .watch(fireImmediately: true);
  }

  // 2. Save or update a product locally (Used by Admin)
  Future<void> saveProductLocally(Product product) async {
    await _isar.writeTxn(() async {
      await _isar.products.put(product);
    });
  }

  // 3. Mark a product as locally deleted instead of destroying it (Soft Delete)
  Future<void> deleteProductLocally(String id) async {
    final product = await _isar.products.getById(id);
    if (product != null) {
      final updatedProduct = product.copyWith(
        isDeleted: true,
        isSynced:
            false, // Tells the sync manager to report this deletion online
        updatedAt: DateTime.now(),
      );
      await saveProductLocally(updatedProduct);
    }
  }

  // 4. Fetch all records that have modified local data pending upload
  Future<List<Product>> getUnsyncedProducts() async {
    return await _isar.products.where().isSyncedEqualTo(false).findAll();
  }

  // 5. Update status flags once the SyncManager uploads them successfully
  Future<void> markAsSynced(List<String> ids) async {
    if (ids.isEmpty) return;

    await _isar.writeTxn(() async {
      final products = await _isar.products.getAllById(ids);
      final updates = products
          .whereType<Product>()
          .map((product) => product.copyWith(isSynced: true))
          .toList();

      await _isar.products.putAll(updates);
    });
  }
}
