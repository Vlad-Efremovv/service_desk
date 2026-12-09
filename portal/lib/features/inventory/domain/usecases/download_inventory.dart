import 'dart:typed_data';
import '../repositories/inventory_repository.dart'; // <-- Правильный путь (на уровень выше)

class DownloadInventory {
  final InventoryRepository _repository;
  DownloadInventory(this._repository);

  Future<Uint8List> call() => _repository.downloadFile();
}