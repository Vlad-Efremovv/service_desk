import 'dart:typed_data';

abstract class InventoryRepository {
  Future<Uint8List> downloadFile();
  Future<void> uploadFile(Uint8List bytes);
}