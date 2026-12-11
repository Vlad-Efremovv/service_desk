import '../../domain/entities/inventory_item.dart';

enum InventoryStatus { initial, loading, success, failure }

class InventoryState {
  final InventoryStatus status;
  final List<InventoryItem> items;
  final String? message;

  InventoryState({
    this.status = InventoryStatus.initial,
    this.items = const [],
    this.message,
  });

  InventoryState copyWith({
    InventoryStatus? status,
    List<InventoryItem>? items,
    String? message,
  }) {
    return InventoryState(
      status: status ?? this.status,
      items: items ?? this.items,
      message: message ?? this.message,
    );
  }
}