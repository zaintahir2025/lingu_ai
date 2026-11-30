import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../local_storage/local_storage_provider.dart';

/// All core & advanced features (unlimited hearts, full AI tutor, offline SRS)
/// are completely free for every learner.
final premiumStorageProvider =
    StateNotifierProvider<PremiumStorageNotifier, bool>((ref) {
  final box = ref.watch(localStorageProvider);
  return PremiumStorageNotifier(box);
});

class PremiumStorageNotifier extends StateNotifier<bool> {
  // ignore: unused_field
  final Box _box;

  PremiumStorageNotifier(this._box) : super(true);

  DateTime? get expiryDate => null;

  void refresh() {
    state = true;
  }
}
