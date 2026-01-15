import 'dart:html' as html;
import 'dart:convert';

Future<void> downloadCSV(String csvData, String filename) async {
  final bytes = utf8.encode(csvData);
  final blob = html.Blob([bytes]);
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)
    ..setAttribute('download', '$filename.csv')
    ..click();
  html.Url.revokeObjectUrl(url);
}
