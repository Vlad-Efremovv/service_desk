import '../../domain/entities/inventory_item.dart';

abstract class InventoryEvent {}

class LoadInventory extends InventoryEvent {}
class CreateInventory extends InventoryEvent {
  final InventoryItem item;
  CreateInventory(this.item);
}
class UpdateInventory extends InventoryEvent {
  final InventoryItem item;
  UpdateInventory(this.item);
}
class DeleteInventory extends InventoryEvent {
  final int id;
  DeleteInventory(this.id);
}