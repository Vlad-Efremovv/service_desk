import 'dart:typed_data';
import '../domain/repositories/inventory_repository.dart';
import 'inventory_api.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final InventoryApi _api;
  InventoryRepositoryImpl(this._api);

  @override
  Future<Uint8List> downloadFile() => _api.download();

  @override
  Future<void> uploadFile(Uint8List bytes) => _api.upload(bytes);
}