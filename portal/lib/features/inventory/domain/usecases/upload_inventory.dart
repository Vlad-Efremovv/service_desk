import 'dart:typed_data';
import '../repositories/inventory_repository.dart';

class UploadInventory {
  final InventoryRepository _repository;
  UploadInventory(this._repository);

  Future<void> call(Uint8List bytes) => _repository.uploadFile(bytes);
}