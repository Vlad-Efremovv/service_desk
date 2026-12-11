import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:portal/app/di/injection.dart';
import 'package:portal/app/theme/app_colors.dart';
import '../blocs/inventory_bloc.dart';
import '../blocs/inventory_event.dart';
import '../blocs/inventory_state.dart';
import '../../domain/entities/inventory_item.dart'; // Убедитесь, что путь верный
import 'inventory_edit_dialog.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<InventoryBloc>()..add(LoadInventory()),
      child: const _InventoryView(),
    );
  }
}

class _InventoryView extends StatefulWidget {
  const _InventoryView();

  @override
  State<_InventoryView> createState() => _InventoryViewState();
}

class _InventoryViewState extends State<_InventoryView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final bloc = context.read<InventoryBloc>();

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
          'Оборудование',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 24, color: c.text),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: c.text),
            tooltip: 'Добавить',
            onPressed: () => showDialog(
              context: context,
              builder: (_) => InventoryEditDialog(bloc: bloc),
            ),
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: c.text),
            tooltip: 'Обновить',
            onPressed: () => bloc.add(LoadInventory()),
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
        },
        builder: (context, state) {
          if (state.status == InventoryStatus.loading && state.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.items.isEmpty) {
            return Center(
              child: Text(
                'Оборудование не найдено',
                style: TextStyle(fontSize: 18, color: c.textSecondary),
              ),
            );
          }

          final filteredItems = state.items.where((item) {
            final query = _searchQuery.toLowerCase();
            return item.name.toLowerCase().contains(query) ||
                item.serialNumber.toLowerCase().contains(query) ||
                item.location.toLowerCase().contains(query) ||
                item.responsiblePerson.toLowerCase().contains(query) ||
                item.userName.toLowerCase().contains(query) ||
                item.usageStartDate.toLowerCase().contains(query);
          }).toList();

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200), // Ограничиваем ширину
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // --- ПОИСК ---
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _searchQuery = value),
                      style: TextStyle(color: c.text),
                      decoration: InputDecoration(
                        hintText: 'Поиск по любому столбцу...',
                        hintStyle: TextStyle(color: c.textSecondary),
                        prefixIcon: Icon(Icons.search, color: c.textSecondary),
                        filled: true,
                        fillColor: c.card,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- КАРТОЧКА С ТАБЛИЦЕЙ ---
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: c.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: c.border),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: filteredItems.isEmpty
                              ? Center(
                                  child: Text(
                                    'По вашему запросу ничего не найдено',
                                    style: TextStyle(fontSize: 16, color: c.textSecondary),
                                  ),
                                )
                              : SingleChildScrollView(
                                  scrollDirection: Axis.vertical,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: DataTable(
                                      headingRowHeight: 56,
                                      dataRowMinHeight: 64,
                                      dataRowMaxHeight: 64,
                                      horizontalMargin: 24,
                                      columnSpacing: 32,
                                      headingRowColor: MaterialStateProperty.all(c.bg),
                                      columns: [
                                        _buildColumn('ID'),
                                        _buildColumn('Наименование'),
                                        _buildColumn('Серийный номер'),
                                        _buildColumn('Расположение'),
                                        _buildColumn('Ответственный'),
                                        _buildColumn('Пользователь'),
                                        _buildColumn('Дата начала использования'),
                                        _buildColumn('Действия'),
                                      ],
                                      rows: filteredItems.map((item) {
                                        return DataRow(
                                          cells: [
                                            DataCell(Text(item.id.toString(), style: TextStyle(color: c.textSecondary))),
                                            DataCell(Text(item.name, style: TextStyle(color: c.text, fontWeight: FontWeight.w600))),
                                            DataCell(Text(item.serialNumber, style: TextStyle(color: c.text))),
                                            DataCell(Text(item.location, style: TextStyle(color: c.text))),
                                            DataCell(Text(item.responsiblePerson, style: TextStyle(color: c.text))),
                                            DataCell(Text(item.userName, style: TextStyle(color: c.text))),
                                            DataCell(Text(item.usageStartDate, style: TextStyle(color: c.textSecondary))),
                                            DataCell(
                                              Row(
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(Icons.edit_outlined, size: 22),
                                                    color: Colors.blue,
                                                    tooltip: 'Редактировать',
                                                    onPressed: () => showDialog(
                                                      context: context,
                                                      builder: (_) => InventoryEditDialog(item: item, bloc: bloc),
                                                    ),
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(Icons.delete_outline, size: 22),
                                                    color: Colors.red,
                                                    tooltip: 'Удалить',
                                                    onPressed: () => bloc.add(DeleteInventory(item.id)),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  DataColumn _buildColumn(String label) {
    return DataColumn(
      label: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }
}