import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

// Use conditional imports for web vs mobile
import 'csv_download.dart';

class CsvExportHelper {
  /// Export data to CSV and save it
  ///
  /// [data] - List of maps containing the data to export
  /// [filename] - Name of the CSV file (without extension)
  /// [headers] - List of column headers
  /// [keys] - List of keys corresponding to the headers (must match the keys in data maps)
  static Future<void> exportToCSV({
    required List<Map<String, dynamic>> data,
    required String filename,
    required List<String> headers,
    required List<String> keys,
  }) async {
    try {
      // Create CSV rows
      List<List<dynamic>> rows = [];

      // Add headers
      rows.add(headers);

      // Add data rows
      for (var item in data) {
        List<dynamic> row = [];
        for (var key in keys) {
          var value = item[key];
          // Convert null to empty string and handle nested objects
          if (value == null) {
            row.add('');
          } else if (value is Map) {
            // If value is a map, try to get 'name' or convert to string
            row.add(value['name'] ?? value.toString());
          } else {
            row.add(value.toString());
          }
        }
        rows.add(row);
      }

      // Convert to CSV string
      String csv = const ListToCsvConverter().convert(rows);

      // Download the CSV
      await downloadCSV(csv, filename);
    } catch (e) {
      throw Exception('Failed to export CSV: $e');
    }
  }
}
