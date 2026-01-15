import 'dart:html' as html;
import 'package:http/http.dart' as http;
import 'package:hrm/config/app_config.dart';

class PdfExportService {
  static Future<void> exportPdf(String endpoint, String jwt) async {
    final url = '${AppConfig.apiBaseUrl}/$endpoint';
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $jwt',
      },
    );

    if (response.statusCode == 200) {
      final blob = html.Blob([response.bodyBytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", "export.pdf")
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      throw Exception('Failed to export PDF');
    }
  }
}
