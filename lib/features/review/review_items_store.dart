import 'package:shared_preferences/shared_preferences.dart';

/// Local cache of order_item_ids this device has already reviewed.
/// Cheap way to hide the "Leave a review" button without a backend change.
/// Replace with a server-provided `has_review` flag on order items later.
class ReviewedItemsStore {
  static const _key = 'reviewed_order_item_ids';

  static Future<Set<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? const []).toSet();
  }

  static Future<void> save(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids.toList());
  }
}