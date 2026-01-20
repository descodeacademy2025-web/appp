import 'dart:convert';

/// Helper utilities for JSON operations
class JsonHelper {
  /// Safely encode object to JSON string
  /// Returns null if encoding fails
  static String? encode(dynamic data) {
    try {
      return jsonEncode(data);
    } catch (e) {
      return null;
    }
  }

  /// Safely decode JSON string to object
  /// Returns null if decoding fails
  static dynamic decode(String jsonString) {
    try {
      return jsonDecode(jsonString);
    } catch (e) {
      return null;
    }
  }

  /// Validate if string is valid JSON
  static bool isValid(String jsonString) {
    try {
      jsonDecode(jsonString);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Pretty print JSON (formatted with indentation)
  static String prettyPrint(dynamic data) {
    try {
      const encoder = JsonEncoder.withIndent('  ');
      return encoder.convert(data);
    } catch (e) {
      return data.toString();
    }
  }

  /// Deep clone a JSON-serializable object
  static T? clone<T>(T object) {
    try {
      final json = jsonEncode(object);
      return jsonDecode(json) as T?;
    } catch (e) {
      return null;
    }
  }
}

