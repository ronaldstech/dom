import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/inventory_repository.dart';
import '../data/product_model.dart';
import 'package:uuid/uuid.dart';

// Provides a clean stream of active products directly to our UI screens
final activeProductsProvider = StreamProvider.autoDispose<List<Product>>((ref) {
  final repository = ref.watch(inventoryRepositoryProvider);
  return repository.watchActiveProducts();
});

// A controller class to handle UI action invocations
final inventoryControllerProvider = Provider((ref) {
  final repository = ref.watch(inventoryRepositoryProvider);
  return InventoryController(repository);
});

class InventoryController {
  final InventoryRepository _repository;
  final _uuid = const Uuid();

  InventoryController(this._repository);

  Future<void> addProduct(
      {required String name, required double price, required int stock}) async {
    final newProduct = Product(
      id: _uuid.v4(), // Generate safe, clash-free UUID offline
      name: name,
      price: price,
      stock: stock,
      updatedAt: DateTime.now(),
      isSynced:
          false, // Explicitly marked false to flag background sync engine later
      isDeleted: false,
    );

    await _repository.saveProductLocally(newProduct);
  }

  Future<void> deleteProduct(String id) async {
    await _repository.deleteProductLocally(id);
  }
}
