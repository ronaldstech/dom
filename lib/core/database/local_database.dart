import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/inventory/data/product_model.dart';

// A global provider to access our database instance across the app safely
final isarProvider = Provider<Isar>((ref) {
  throw UnimplementedError('Initialize Isar in main() first');
});

class LocalDatabaseInitializer {
  static Future<Isar> init() async {
    // Finds the safe storage directory on Android or iOS
    final dir = await getApplicationDocumentsDirectory();

    // Opens the Isar database instance with our generated Product schema
    return await Isar.open(
      [ProductSchema],
      directory: dir.path,
    );
  }
}
