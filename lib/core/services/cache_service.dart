import 'package:hive_flutter/hive_flutter.dart';

class CacheService {
  static const String _boxName = 'goalzone_cache';
  late Box _box;
  bool _initialized = false;

  static final CacheService _instance = CacheService._internal();
  factory CacheService() => _instance;
  CacheService._internal();

  Future<void> init() async {
    if (_initialized) return;
    _box = await Hive.openBox(_boxName);
    _initialized = true;
  }

  Future<void> set(String key, dynamic data, {Duration? expiry}) async {
    await init();
    final entry = {
      'data': data,
      'expiry': expiry != null
          ? DateTime.now().add(expiry).toIso8601String()
          : null,
    };
    await _box.put(key, entry);
  }

  dynamic get(String key) {
    final value = getStale(key);
    if (value == null) return null;
    final entry = _box.get(key);
    final expiry = entry is Map ? entry['expiry'] : null;
    if (expiry != null) {
      final expiryDate = DateTime.tryParse(expiry.toString());
      if (expiryDate == null || DateTime.now().isAfter(expiryDate)) {
        return null;
      }
    }
    return value;
  }

  /// Returns the last stored value even when its TTL has elapsed.
  /// Useful as an offline fallback after a fresh network request fails.
  dynamic getStale(String key) {
    if (!_initialized) return null;
    final entry = _box.get(key);
    if (entry is! Map || !entry.containsKey('data')) return null;
    return entry['data'];
  }

  Future<void> remove(String key) async {
    await init();
    await _box.delete(key);
  }

  Future<void> clear() async {
    await init();
    await _box.clear();
  }

  bool hasValid(String key) => get(key) != null;
}
