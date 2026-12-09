import 'package:excel/excel.dart';

enum InventoryStatus { initial, loading, success, failure }

class InventoryState {
  final InventoryStatus status;
  final String? message;
  final List<List<Data?>>? excelData;

  InventoryState({
    this.status = InventoryStatus.initial,
    this.message,
    this.excelData,
  });

  InventoryState copyWith({
    InventoryStatus? status,
    String? message,
    List<List<Data?>>? excelData,
  }) {
    return InventoryState(
      status: status ?? this.status,
      message: message ?? this.message,
      excelData: excelData ?? this.excelData,
    );
  }
}