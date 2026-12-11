import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'inventory_event.dart';
import 'inventory_state.dart';
import '../../domain/entities/inventory_item.dart';

class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final String apiBase;
  InventoryBloc({required this.apiBase}) : super(InventoryState()) {
    on<LoadInventory>(_onLoad);
    on<CreateInventory>(_onCreate);
    on<UpdateInventory>(_onUpdate);
    on<DeleteInventory>(_onDelete);
  }

  Future<void> _onLoad(LoadInventory event, Emitter<InventoryState> emit) async {
    emit(state.copyWith(status: InventoryStatus.loading));
    try {
      final response = await http.get(Uri.parse('$apiBase/api/inventory'));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final items = data.map((e) => InventoryItem.fromJson(e)).toList();
        emit(state.copyWith(status: InventoryStatus.success, items: items));
      } else {
        emit(state.copyWith(status: InventoryStatus.failure, message: 'Ошибка загрузки'));
      }
    } catch (e) {
      emit(state.copyWith(status: InventoryStatus.failure, message: e.toString()));
    }
  }

  Future<void> _onCreate(CreateInventory event, Emitter<InventoryState> emit) async {
    try {
      await http.post(
        Uri.parse('$apiBase/api/inventory'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(event.item.toJson()),
      );
      add(LoadInventory());
    } catch (e) {
      emit(state.copyWith(status: InventoryStatus.failure, message: e.toString()));
    }
  }

  Future<void> _onUpdate(UpdateInventory event, Emitter<InventoryState> emit) async {
    try {
      await http.put(
        Uri.parse('$apiBase/api/inventory/${event.item.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(event.item.toJson()),
      );
      add(LoadInventory());
    } catch (e) {
      emit(state.copyWith(status: InventoryStatus.failure, message: e.toString()));
    }
  }

  Future<void> _onDelete(DeleteInventory event, Emitter<InventoryState> emit) async {
    try {
      await http.delete(Uri.parse('$apiBase/api/inventory/${event.id}'));
      add(LoadInventory());
    } catch (e) {
      emit(state.copyWith(status: InventoryStatus.failure, message: e.toString()));
    }
  }
}