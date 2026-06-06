import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/database/local_database.dart';
import 'features/inventory/presentation/inventory_controller.dart';
import 'features/inventory/presentation/add_product_sheet.dart';

void main() async {
  // Ensure Flutter engine bindings are initialized before database boot
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize the local database file system
  final isarInstance = await LocalDatabaseInitializer.init();

  runApp(
    ProviderScope(
      overrides: [
        // Inject the opened database instance into the Riverpod state graph
        isarProvider.overrideWithValue(isarInstance),
      ],
      child: const MainApp(),
    ),
  );
}

// Simple state provider to simulate switching between Admin and Seller roles
final roleProvider = StateProvider<String>((ref) => 'Admin');

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentRole = ref.watch(roleProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6750A4), // Modern purple palette
      ),
      home: Scaffold(
        appBar: AppBar(
          title: Text('$currentRole Dashboard',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          actions: [
            // Dynamic Toggle Button to easily test both user paths
            PopupMenuButton<String>(
              onSelected: (role) =>
                  ref.read(roleProvider.notifier).state = role,
              icon: const Icon(Icons.supervised_user_circle),
              itemBuilder: (context) => [
                const PopupMenuItem(
                    value: 'Admin', child: Text('Switch to Admin')),
                const PopupMenuItem(
                    value: 'Seller', child: Text('Switch to Seller')),
              ],
            )
          ],
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: currentRole == 'Admin'
              ? const AdminDashboard(key: ValueKey('Admin'))
              : const SellerDashboard(key: ValueKey('Seller')),
        ),
      ),
    );
  }
}

// --- ADMIN SCREEN (Adding & Managing Products) ---
class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watches Isar stream updates reactively
    final productsAsync = ref.watch(activeProductsProvider);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Inventory Control',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text(
              'Items saved here persist completely offline, waiting for backend synchronization.'),
          const Divider(height: 24),
          Expanded(
            child: productsAsync.when(
              data: (products) {
                if (products.isEmpty) {
                  return const Center(
                      child: Text(
                          'No products found. Tap the button below to add one.'));
                }
                return ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final item = products[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        title: Text(item.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                            'Stock: ${item.stock} units  •  Price: \$${item.price.toStringAsFixed(2)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Show warning indicator if item hasn't uploaded yet
                            if (!item.isSynced)
                              const Tooltip(
                                message: 'Pending Sync to Online DB',
                                child: Icon(Icons.cloud_upload_outlined,
                                    color: Colors.orange),
                              ),
                            IconButton(
                              icon: const Icon(Icons.delete_sweep,
                                  color: Colors.redAccent),
                              onPressed: () => ref
                                  .read(inventoryControllerProvider)
                                  .deleteProduct(item.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) =>
                  Center(child: Text('Local DB Error: $err')),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: FloatingActionButton.extended(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (context) => const AddProductSheet(),
                );
              },
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add New Product'),
            ),
          ),
        ],
      ),
    );
  }
}

// --- SELLER SCREEN (Point of Sale Interface Placeholder) ---
class SellerDashboard extends StatelessWidget {
  const SellerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Point of Sale Terminal',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green)),
          SizedBox(height: 8),
          Text(
              'Sellers can process checkouts instantly with zero lag. Updates sync back dynamically.'),
          Expanded(
            child: Center(
              child: Icon(Icons.qr_code_scanner, size: 80, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
