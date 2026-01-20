import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for safe JSON read/write operations with local storage
/// Provides error handling, validation, and type safety
class JsonStorageService {
  static const String _defaultPrefix = 'app_data_';

  /// Write JSON data to SharedPreferences safely
  /// 
  /// [key] - Storage key
  /// [data] - Data to serialize (must be JSON-serializable)
  /// [prefix] - Optional prefix for the key
  /// 
  /// Returns true if successful, false otherwise
  static Future<bool> writeJson({
    required String key,
    required dynamic data,
    String? prefix,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storageKey = _buildKey(key, prefix);
      
      // Validate data is JSON-serializable
      final jsonString = jsonEncode(data);
      
      // Write to SharedPreferences
      final success = await prefs.setString(storageKey, jsonString);
      
      return success;
    } catch (e) {
      // Log error (in production, use proper logging)
      print('Error writing JSON for key $key: $e');
      return false;
    }
  }

  /// Read JSON data from SharedPreferences safely
  /// 
  /// [key] - Storage key
  /// [prefix] - Optional prefix for the key
  /// 
  /// Returns the decoded JSON data, or null if not found or error
  static Future<dynamic> readJson({
    required String key,
    String? prefix,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storageKey = _buildKey(key, prefix);
      
      final jsonString = prefs.getString(storageKey);
      
      if (jsonString == null) {
        return null;
      }
      
      // Decode JSON
      final data = jsonDecode(jsonString);
      
      return data;
    } catch (e) {
      // Log error (in production, use proper logging)
      print('Error reading JSON for key $key: $e');
      return null;
    }
  }

  /// Read JSON data and parse to a specific type
  /// 
  /// [key] - Storage key
  /// [parser] - Function to parse JSON to desired type
  /// [prefix] - Optional prefix for the key
  /// 
  /// Returns parsed object or null if not found or error
  static Future<T?> readJsonAs<T>({
    required String key,
    required T Function(Map<String, dynamic>) parser,
    String? prefix,
  }) async {
    try {
      final jsonData = await readJson(key: key, prefix: prefix);
      
      if (jsonData == null) {
        return null;
      }
      
      if (jsonData is! Map<String, dynamic>) {
        print('Error: Expected Map<String, dynamic> for key $key');
        return null;
      }
      
      return parser(jsonData);
    } catch (e) {
      print('Error parsing JSON as $T for key $key: $e');
      return null;
    }
  }

  /// Read JSON array and parse to list of specific type
  /// 
  /// [key] - Storage key
  /// [parser] - Function to parse each JSON object to desired type
  /// [prefix] - Optional prefix for the key
  /// 
  /// Returns list of parsed objects or empty list if not found or error
  static Future<List<T>> readJsonListAs<T>({
    required String key,
    required T Function(Map<String, dynamic>) parser,
    String? prefix,
  }) async {
    try {
      final jsonData = await readJson(key: key, prefix: prefix);
      
      if (jsonData == null) {
        return [];
      }
      
      if (jsonData is! List) {
        print('Error: Expected List for key $key');
        return [];
      }
      
      return jsonData
          .map((item) {
            try {
              if (item is Map<String, dynamic>) {
                return parser(item);
              }
              return null;
            } catch (e) {
              print('Error parsing item in list: $e');
              return null;
            }
          })
          .whereType<T>()
          .toList();
    } catch (e) {
      print('Error parsing JSON list as List<$T> for key $key: $e');
      return [];
    }
  }

  /// Write list of objects as JSON array
  /// 
  /// [key] - Storage key
  /// [items] - List of items to serialize
  /// [toJson] - Function to convert item to JSON
  /// [prefix] - Optional prefix for the key
  /// 
  /// Returns true if successful, false otherwise
  static Future<bool> writeJsonList<T>({
    required String key,
    required List<T> items,
    required Map<String, dynamic> Function(T) toJson,
    String? prefix,
  }) async {
    try {
      final jsonList = items.map((item) => toJson(item)).toList();
      return await writeJson(key: key, data: jsonList, prefix: prefix);
    } catch (e) {
      print('Error writing JSON list for key $key: $e');
      return false;
    }
  }

  /// Check if a key exists in storage
  /// 
  /// [key] - Storage key
  /// [prefix] - Optional prefix for the key
  /// 
  /// Returns true if key exists, false otherwise
  static Future<bool> containsKey({
    required String key,
    String? prefix,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storageKey = _buildKey(key, prefix);
      return prefs.containsKey(storageKey);
    } catch (e) {
      print('Error checking key existence for $key: $e');
      return false;
    }
  }

  /// Delete data by key
  /// 
  /// [key] - Storage key
  /// [prefix] - Optional prefix for the key
  /// 
  /// Returns true if successful, false otherwise
  static Future<bool> delete({
    required String key,
    String? prefix,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storageKey = _buildKey(key, prefix);
      return await prefs.remove(storageKey);
    } catch (e) {
      print('Error deleting key $key: $e');
      return false;
    }
  }

  /// Clear all data with a specific prefix
  /// 
  /// [prefix] - Prefix to filter keys
  /// 
  /// Returns true if successful, false otherwise
  static Future<bool> clearByPrefix(String prefix) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      final prefixKey = _buildKey('', prefix);
      
      final keysToRemove = keys.where((key) => key.startsWith(prefixKey)).toList();
      
      for (final key in keysToRemove) {
        await prefs.remove(key);
      }
      
      return true;
    } catch (e) {
      print('Error clearing data by prefix $prefix: $e');
      return false;
    }
  }

  /// Clear all app data
  /// 
  /// Returns true if successful, false otherwise
  static Future<bool> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.clear();
    } catch (e) {
      print('Error clearing all data: $e');
      return false;
    }
  }

  /// Get all keys with a specific prefix
  /// 
  /// [prefix] - Prefix to filter keys
  /// 
  /// Returns list of keys
  static Future<List<String>> getKeysByPrefix(String prefix) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      final prefixKey = _buildKey('', prefix);
      
      return keys.where((key) => key.startsWith(prefixKey)).toList();
    } catch (e) {
      print('Error getting keys by prefix $prefix: $e');
      return [];
    }
  }

  /// Validate JSON string
  /// 
  /// [jsonString] - JSON string to validate
  /// 
  /// Returns true if valid JSON, false otherwise
  static bool isValidJson(String jsonString) {
    try {
      jsonDecode(jsonString);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Build storage key with prefix
  static String _buildKey(String key, String? prefix) {
    if (prefix != null && prefix.isNotEmpty) {
      return '${prefix}_$key';
    }
    return '$_defaultPrefix$key';
  }

  /// Backup data to a Map (useful for migration or export)
  /// 
  /// [prefix] - Optional prefix to filter keys
  /// 
  /// Returns Map of all data
  static Future<Map<String, dynamic>> backupData({String? prefix}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      final prefixKey = prefix != null ? _buildKey('', prefix) : _defaultPrefix;
      
      final filteredKeys = keys.where((key) => key.startsWith(prefixKey)).toList();
      
      final backup = <String, dynamic>{};
      
      for (final key in filteredKeys) {
        final value = prefs.get(key);
        if (value is String && isValidJson(value)) {
          backup[key] = jsonDecode(value);
        } else {
          backup[key] = value;
        }
      }
      
      return backup;
    } catch (e) {
      print('Error backing up data: $e');
      return {};
    }
  }

  /// Restore data from a Map (useful for migration or import)
  /// 
  /// [data] - Map of data to restore
  /// 
  /// Returns true if successful, false otherwise
  static Future<bool> restoreData(Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      for (final entry in data.entries) {
        if (entry.value is Map || entry.value is List) {
          await prefs.setString(entry.key, jsonEncode(entry.value));
        } else if (entry.value is String) {
          await prefs.setString(entry.key, entry.value);
        } else if (entry.value is int) {
          await prefs.setInt(entry.key, entry.value);
        } else if (entry.value is double) {
          await prefs.setDouble(entry.key, entry.value);
        } else if (entry.value is bool) {
          await prefs.setBool(entry.key, entry.value);
        }
      }
      
      return true;
    } catch (e) {
      print('Error restoring data: $e');
      return false;
    }
  }
}

