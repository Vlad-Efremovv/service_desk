import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../blocs/inventory_bloc.dart';
import '../blocs/inventory_event.dart';
import '../../domain/entities/inventory_item.dart';

class InventoryEditDialog extends StatefulWidget {
  final InventoryItem? item;
  final InventoryBloc bloc; // <-- Обязательное поле

  const InventoryEditDialog({
    super.key,
    this.item,
    required this.bloc,
  });

  @override
  State<InventoryEditDialog> createState() => _InventoryEditDialogState();
}

class _InventoryEditDialogState extends State<InventoryEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _serialCtrl;
  late TextEditingController _locationCtrl;
  late TextEditingController _responsibleCtrl;
  late TextEditingController _userCtrl;
  late TextEditingController _dateCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.item?.name ?? '');
    _serialCtrl = TextEditingController(text: widget.item?.serialNumber ?? '');
    _locationCtrl = TextEditingController(text: widget.item?.location ?? '');
    _responsibleCtrl = TextEditingController(text: widget.item?.responsiblePerson ?? '');
    _userCtrl = TextEditingController(text: widget.item?.userName ?? '');

    String initialDate = '';
    if (widget.item?.usageStartDate != null && widget.item!.usageStartDate.isNotEmpty) {
      try {
        final parsed = DateTime.parse(widget.item!.usageStartDate);
        initialDate = DateFormat('dd.MM.yyyy').format(parsed);
      } catch (_) {
        initialDate = widget.item!.usageStartDate;
      }
    }
    _dateCtrl = TextEditingController(text: initialDate);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _serialCtrl.dispose();
    _locationCtrl.dispose();
    _responsibleCtrl.dispose();
    _userCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final initialDate = _dateCtrl.text.isNotEmpty
        ? DateFormat('dd.MM.yyyy').parse(_dateCtrl.text)
        : DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _dateCtrl.text = DateFormat('dd.MM.yyyy').format(picked);
      });
    }
  }

  void _save() {
    print('>>> 1. НАЖАТА КНОПКА СОХРАНИТЬ');

    if (!_formKey.currentState!.validate()) {
      print('>>> 2. ВАЛИДАЦИЯ НЕ ПРОЙДЕНА');
      return;
    }

    print('>>> 3. ВАЛИДАЦИЯ ПРОЙДЕНА, СОБИРАЕМ ДАННЫЕ...');

    String dateForBackend = _dateCtrl.text;
    try {
      final parsed = DateFormat('dd.MM.yyyy').parse(_dateCtrl.text);
      dateForBackend = DateFormat('yyyy-MM-dd').format(parsed);
    } catch (e) {
      print('>>> Ошибка парсинга даты: $e');
    }

    final newItem = InventoryItem(
      id: widget.item?.id ?? 0,
      name: _nameCtrl.text,
      serialNumber: _serialCtrl.text,
      location: _locationCtrl.text,
      responsiblePerson: _responsibleCtrl.text,
      userName: _userCtrl.text,
      usageStartDate: dateForBackend,
    );

    print('>>> 4. ОТПРАВЛЯЕМ В BLOC');
    if (widget.item == null) {
      widget.bloc.add(CreateInventory(newItem));
    } else {
      widget.bloc.add(UpdateInventory(newItem));
    }

    print('>>> 5. ЗАКРЫВАЕМ ДИАЛОГ');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF2C2C2C) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return AlertDialog(
      backgroundColor: dialogBg,
      surfaceTintColor: Colors.transparent,
      title: Text(
        widget.item == null ? 'Добавить оборудование' : 'Редактировать',
        style: TextStyle(color: textColor),
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  style: TextStyle(color: textColor),
                  decoration: const InputDecoration(labelText: 'Наименование'),
                  validator: (v) => v!.isEmpty ? 'Введите наименование' : null,
                ),
                TextFormField(
                  controller: _serialCtrl,
                  style: TextStyle(color: textColor),
                  decoration: const InputDecoration(labelText: 'Серийный номер'),
                  validator: (v) => v!.isEmpty ? 'Введите номер' : null,
                ),
                TextFormField(
                  controller: _locationCtrl,
                  style: TextStyle(color: textColor),
                  decoration: const InputDecoration(labelText: 'Расположение'),
                  validator: (v) => v!.isEmpty ? 'Введите кабинет' : null,
                ),
                TextFormField(
                  controller: _responsibleCtrl,
                  style: TextStyle(color: textColor),
                  decoration: const InputDecoration(labelText: 'Ответственный (ФИО)'),
                  validator: (v) => v!.isEmpty ? 'Введите ФИО' : null,
                ),
                TextFormField(
                  controller: _userCtrl,
                  style: TextStyle(color: textColor),
                  decoration: const InputDecoration(labelText: 'Пользователь (ФИО)'),
                  validator: (v) => v!.isEmpty ? 'Введите ФИО' : null,
                ),
                TextFormField(
                  controller: _dateCtrl,
                  readOnly: true,
                  style: TextStyle(color: textColor),
                  decoration: InputDecoration(
                    labelText: 'Дата начала использования',
                    hintText: 'дд.мм.гггг',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: _pickDate,
                    ),
                  ),
                  onTap: _pickDate,
                  validator: (v) => v == null || v.isEmpty ? 'Выберите дату' : null,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}