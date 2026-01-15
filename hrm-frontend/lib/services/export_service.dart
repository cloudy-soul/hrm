import 'package:csv/csv.dart';
import 'dart:html' as html;

class ExportService {
  static void exportToCsv(List<List<dynamic>> data, String fileName) {
    final csvData = const ListToCsvConverter().convert(data);
    final blob = html.Blob([csvData], 'text/csv');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute("download", fileName)
      ..click();
    html.Url.revokeObjectUrl(url);
  }
}
