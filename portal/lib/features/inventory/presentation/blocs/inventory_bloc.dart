import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:universal_html/html.dart' as html;
import 'package:excel/excel.dart';
import '../../domain/usecases/download_inventory.dart';
import '../../domain/usecases/upload_inventory.dart';
import 'inventory_event.dart';
import 'inventory_state.dart';

class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final DownloadInventory _downloadInventory;
  final UploadInventory _uploadInventory;

  InventoryBloc({
    required DownloadInventory downloadInventory,
    required UploadInventory uploadInventory,
  })  : _downloadInventory = downloadInventory,
        _uploadInventory = uploadInventory,
        super(InventoryState()) {
    on<DownloadInventoryFile>(_onDownload);
    on<UploadInventoryFile>(_onUpload);
    on<LoadInventoryData>(_onLoadData);
  }

  // 1. Скачивание файла (сохраняет на компьютер пользователя)
  Future<void> _onDownload(DownloadInventoryFile event, Emitter<InventoryState> emit) async {
    emit(state.copyWith(status: InventoryStatus.loading));
    try {
      final bytes = await _downloadInventory();
      
      // Логика скачивания для Web (создаем ссылку и кликаем по ней)
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', 'inventory.xlsx')
        ..click();
      html.Url.revokeObjectUrl(url);
      
      emit(state.copyWith(status: InventoryStatus.success, message: 'Файл скачан'));
    } catch (e) {
      emit(state.copyWith(status: InventoryStatus.failure, message: 'Ошибка скачивания: $e'));
    }
  }

  // 2. Загрузка нового файла на сервер
  Future<void> _onUpload(UploadInventoryFile event, Emitter<InventoryState> emit) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      withData: true, // Важно для Web, чтобы получить байты
    );

    if (result == null || result.files.single.bytes == null) return;

    emit(state.copyWith(status: InventoryStatus.loading));
    try {
      await _uploadInventory(result.files.single.bytes!);
      
      // После успешной загрузки автоматически перечитываем файл, чтобы обновить таблицу
      add(LoadInventoryData()); 
      
      emit(state.copyWith(status: InventoryStatus.success, message: 'Файл успешно загружен!'));
    } catch (e) {
      emit(state.copyWith(status: InventoryStatus.failure, message: 'Ошибка загрузки: $e'));
    }
  }

  // 3. Чтение и парсинг файла для отображения таблицы на экране
  Future<void> _onLoadData(LoadInventoryData event, Emitter<InventoryState> emit) async {
    emit(state.copyWith(status: InventoryStatus.loading));
    try {
      // Скачиваем байты файла
      final bytes = await _downloadInventory();
      
      // Парсим Excel
      final excel = Excel.decodeBytes(bytes);
      
      // Берем первый лист
      final tableName = excel.tables.keys.first;
      final table = excel.tables[tableName];
      
      if (table != null && table.rows.isNotEmpty) {
        emit(state.copyWith(
          status: InventoryStatus.success, 
          excelData: table.rows,
          message: null, // Сбрасываем сообщение
        ));
      } else {
        emit(state.copyWith(
          status: InventoryStatus.failure, 
          message: 'Файл пуст или не содержит данных',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: InventoryStatus.failure, 
        message: 'Ошибка чтения файла: $e',
      ));
    }
  }
}