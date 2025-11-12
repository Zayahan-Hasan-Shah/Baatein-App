import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

class FileService {
  static Future<Map<String, String>?> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.any,
    );

    if (result != null) {
      File file = File(result.files.single.path!);
      if (file.lengthSync() > 5 * 1024) {
        return null;
      }
      final dir = await getApplicationDocumentsDirectory();
      final newFile = await file.copy(
        '${dir.path}/${result.files.single.name}',
      );
      return {'path': newFile.path, 'name': result.files.single.name};
    }
  }
}
