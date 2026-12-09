import 'dart:io';

class InventoryService {
  final String _filePath = 'uploads/inventory.xlsx';

  Future<File?> getFile() async {
    final file = File(_filePath);
    if (await file.exists()) {
      return file;
    }
    return null;
  }

  Future<void> saveFile(List<int> bytes) async {
    final file = File(_filePath);
    // Создаем папку, если ее нет
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);
  }
}