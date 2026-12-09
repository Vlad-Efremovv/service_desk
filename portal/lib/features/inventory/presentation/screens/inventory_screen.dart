import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:excel/excel.dart';
import 'package:portal/app/di/injection.dart';
import 'package:portal/app/theme/app_colors.dart';
import 'package:portal/features/inventory/presentation/blocs/inventory_bloc.dart';

import '../blocs/inventory_event.dart';
import '../blocs/inventory_state.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // Загружаем данные при входе на экран
      create: (_) => sl<InventoryBloc>()..add(LoadInventoryData()),
      child: const _InventoryView(),
    );
  }
}

class _InventoryView extends StatelessWidget {
  const _InventoryView();

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: c.text),
          onPressed: () => context.go('/admin'),
        ),
        title: Text(
          'Инвентаризация',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 24, color: c.text),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: c.text),
            tooltip: 'Обновить',
            onPressed: () => context.read<InventoryBloc>().add(LoadInventoryData()),
          ),
          IconButton(
            icon: Icon(Icons.upload_file, color: c.text),
            tooltip: 'Загрузить новый файл',
            onPressed: () => context.read<InventoryBloc>().add(UploadInventoryFile()),
          ),
        ],
      ),
      body: BlocConsumer<InventoryBloc, InventoryState>(
        listener: (context, state) {
          if (state.status == InventoryStatus.failure && state.message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message!), backgroundColor: Colors.red),
            );
          }
          if (state.status == InventoryStatus.success && state.message != null) {
             ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message!), backgroundColor: Colors.green),
            );
          }
        },
        builder: (context, state) {
          // 1. Состояние загрузки
          if (state.status == InventoryStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Ошибка
          if (state.status == InventoryStatus.failure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message ?? 'Произошла ошибка', style: TextStyle(fontSize: 18, color: c.text)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<InventoryBloc>().add(LoadInventoryData()),
                    child: const Text('Попробовать снова'),
                  )
                ],
              ),
            );
          }

          // 3. Есть данные для отображения (Таблица)
          if (state.excelData != null && state.excelData!.isNotEmpty) {
            return _buildExcelTable(context, state.excelData!);
          }

          // 4. Файла нет или он пуст
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.table_chart_rounded, size: 120, color: c.textSecondary),
                const SizedBox(height: 24),
                Text(
                  'Файл инвентаризации не найден',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: c.text),
                ),
                const SizedBox(height: 8),
                Text(
                  'Загрузите файл .xlsx, чтобы начать работу',
                  style: TextStyle(fontSize: 16, color: c.textSecondary),
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () => context.read<InventoryBloc>().add(UploadInventoryFile()),
                  icon: const Icon(Icons.upload),
                  label: const Text('Загрузить Excel'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Виджет таблицы
  Widget _buildExcelTable(BuildContext context, List<List<Data?>> rows) {
    final c = context.appColors;
    
    // Первая строка — заголовки
    final headers = rows.first;
    // Остальные строки — данные
    final dataRows = rows.skip(1).toList();

    return Scrollbar(
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(c.card),
            dataRowColor: MaterialStateProperty.all(c.bg),
            headingTextStyle: TextStyle(fontWeight: FontWeight.bold, color: c.text),
            dataTextStyle: TextStyle(color: c.text),
            columns: headers.map((header) {
              return DataColumn(
                label: Text(header?.value.toString() ?? ''),
              );
            }).toList(),
            rows: dataRows.map((row) {
              return DataRow(
                cells: row.map((cell) {
                  return DataCell(
                    Text(cell?.value.toString() ?? ''),
                  );
                }).toList(),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}