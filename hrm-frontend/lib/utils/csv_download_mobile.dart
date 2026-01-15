import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> downloadCSV(String csvData, String filename) async {
  try {
    // Request storage permission (for Android)
    if (Platform.isAndroid) {
      var status = await Permission.storage.status;
      if (!status.isGranted) {
        await Permission.storage.request();
      }
    }

    // Get the directory
    Directory? directory;
    if (Platform.isAndroid) {
      directory = await getExternalStorageDirectory();
    } else {
      directory = await getApplicationDocumentsDirectory();
    }

    if (directory == null) {
      throw Exception('Could not access storage directory');
    }

    // Create file path
    String filePath = '${directory.path}/$filename.csv';

    // Write to file
    File file = File(filePath);
    await file.writeAsString(csvData);

    // Open the file
    await OpenFile.open(filePath);

    print('CSV exported successfully to: $filePath');
  } catch (e) {
    throw Exception('Failed to save CSV file: $e');
  }
}
