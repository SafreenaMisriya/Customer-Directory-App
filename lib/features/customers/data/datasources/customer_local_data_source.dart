import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/customer.dart';
import '../models/customer_model.dart';

/// Stores the last successful directory page list on disk.
class CustomerLocalDataSource {
  const CustomerLocalDataSource(this._preferences);

  final SharedPreferences _preferences;

  static const cacheKey = 'cached_customers_v1';

  Future<void> cache(List<Customer> customers) {
    final encoded = jsonEncode(customers.map(CustomerModel.toCacheJson).toList());
    return _preferences.setString(cacheKey, encoded);
  }

  List<Customer> read() {
    final raw = _preferences.getString(cacheKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CustomerModel.fromJson)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }
}
