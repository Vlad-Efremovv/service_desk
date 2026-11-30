import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/ticket.dart';
import '../services/ticket_api.dart';
import '../widgets/status_chip.dart';

class TicketDetailScreen extends StatefulWidget {
  final int ticketId;
  const TicketDetailScreen({super.key, required this.ticketId});
  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final _api = TicketApi();
  Ticket? _ticket;
  bool _loading = true;
  String? _error;
  TicketStatus? _newStatus;
  final _assigneeCtrl = TextEditingController();
  final _assigneeFocus = FocusNode();
  bool _saving = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _assigneeCtrl.dispose();
    _assigneeFocus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final t = await _api.fetchOne(widget.ticketId);
      if (!mounted) return;
      setState(() {
        _ticket = t;
        _newStatus = t.status;
        _assigneeCtrl.text = t.assignee ?? '';
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (_ticket == null || _newStatus == null) return;
    setState(() => _saving = true);
    try {
      await _api.updateStatus(
        _ticket!.id,
        _newStatus!,
        assignee: _assigneeCtrl.text.trim(),
      );
      _changed = true;
      if (mounted) {
        _toast('Статус обновлён', success: true);
        await _load();
      }
    } catch (e) {
      if (mounted) _toast('Ошибка: $e', success: false);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _toast(String text, {required bool success}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(24),
        width: 360,
        backgroundColor: success
            ? const Color(0xFF1C1C1E)
            : const Color(0xFFB3261E),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удалить заявку?'),
        content:
            Text('Заявка #${_ticket!.id} будет удалена безвозвратно.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB3261E),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _api.delete(_ticket!.id);
      if (mounted) context.pop(true);
    } catch (e) {
      if (mounted) _toast('Ошибка удаления: $e', success: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF161618) : const Color(0xFFF5F5F7);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.pop(_changed);
      },
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                children: [
                  // ── Top bar ──
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                    child: Row(
                      children: [
                        _BackBtn(onTap: () => context.pop(_changed)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _ticket != null
                                ? 'Заявка #${_ticket!.id}'
                                : 'Заявка',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1D1D1F),
                            ),
                          ),
                        ),
                        if (_ticket != null) ...[
                          _IconBtn(
                            icon: Icons.refresh_rounded,
                            tooltip: 'Обновить',
                            onTap: _load,
                          ),
                          const SizedBox(width: 8),
                          _IconBtn(
                            icon: Icons.delete_outline_rounded,
                            tooltip: 'Удалить',
                            danger: true,
                            onTap: _delete,
                          ),
                        ],
                      ],
                    ),
                  ),

                  // ── Контент ──
                  Expanded(child: _buildBody()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? const Color(0xFF2E2E30) : const Color(0xFFE5E5EA);
    final subtle =
        isDark ? const Color(0xFF8E8E93) : const Color(0xFF6E6E73);

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 48, color: Colors.red),
            const SizedBox(height: 8),
            Text(
              'Ошибка: $_error',
              style: TextStyle(color: subtle, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final t = _ticket!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        // ── Карточка «Информация» ──
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionTitle('Информация'),
              const SizedBox(height: 12),
              _InfoRow(label: 'Статус', child: StatusChip(t.status)),
              _divider(border),
              _InfoRow(label: 'Автор', child: _value(t.author)),
              _divider(border),
              _InfoRow(label: 'Кабинет', child: _value(t.cabinet)),
              _divider(border),
              _InfoRow(label: 'Категория', child: _value(t.categoryLabel)),
              _divider(border),
              _InfoRow(label: 'Срочность', child: _value(t.urgencyLabel)),
              _divider(border),
              _InfoRow(
                label: 'Исполнитель',
                child: _value(t.assignee ?? '—'),
              ),
              if (t.createdAt != null) ...[
                _divider(border),
                _InfoRow(
                  label: 'Создана',
                  child: _value(_formatDate(t.createdAt!)),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Карточка «Описание» ──
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionTitle('Описание'),
              const SizedBox(height: 8),
              Text(
                t.description?.isNotEmpty == true
                    ? t.description!
                    : 'Не указано',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: t.description?.isNotEmpty == true
                      ? (isDark ? Colors.white : const Color(0xFF1D1D1F))
                      : subtle,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Карточка «Изменить» ──
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionTitle('Изменить'),
              const SizedBox(height: 16),
              _LabeledField(
                label: 'Новый статус',
                child: _DesktopDropdown<TicketStatus>(
                  value: _newStatus,
                  items: TicketStatus.values
                      .map((s) =>
                          DropdownMenuItem(value: s, child: Text(s.label)))
                      .toList(),
                  onChanged: (v) => setState(() => _newStatus = v),
                ),
              ),
              const SizedBox(height: 16),
              _LabeledField(
                label: 'Исполнитель',
                child: _DesktopTextField(
                  controller: _assigneeCtrl,
                  focusNode: _assigneeFocus,
                  hint: 'Имя исполнителя',
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Spacer(),
                  SizedBox(
                    height: 40,
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF007AFF),
                        foregroundColor: Colors.white,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Сохранить изменения',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _value(String text) => Text(
        text,
        style: const TextStyle(fontSize: 14, height: 1.4),
      );

  Widget _divider(Color border) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Container(height: 1, color: border),
      );

  String _formatDate(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}.${two(dt.month)}.${dt.year} '
        '${two(dt.hour)}:${two(dt.minute)}';
  }
}

// ───────────────────────── Общие компоненты ─────────────────────────

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E20) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2E2E30) : const Color(0xFFE5E5EA),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.25 : 0.04),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtle =
        isDark ? const Color(0xFF8E8E93) : const Color(0xFF6E6E73);
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: subtle,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final Widget child;
  const _InfoRow({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtle =
        isDark ? const Color(0xFF8E8E93) : const Color(0xFF6E6E73);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: TextStyle(fontSize: 14, color: subtle),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: child),
      ],
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  const _LabeledField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : const Color(0xFF1D1D1F),
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _DesktopTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;

  const _DesktopTextField({
    required this.controller,
    required this.focusNode,
    required this.hint,
  });

  @override
  State<_DesktopTextField> createState() => _DesktopTextFieldState();
}

class _DesktopTextFieldState extends State<_DesktopTextField> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final focused = widget.focusNode.hasFocus;
    final fill = isDark ? const Color(0xFF262628) : const Color(0xFFF5F5F7);
    final border = focused
        ? const Color(0xFF007AFF)
        : (isDark ? const Color(0xFF353537) : const Color(0xFFE5E5EA));

    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border, width: focused ? 1.5 : 1),
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        style: TextStyle(
          fontSize: 15,
          color: isDark ? Colors.white : const Color(0xFF1D1D1F),
        ),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle:
              const TextStyle(fontSize: 15, color: Color(0xFF8E8E93)),
          border: InputBorder.none,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }
}

class _DesktopDropdown<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _DesktopDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark ? const Color(0xFF262628) : const Color(0xFFF5F5F7);
    final border = isDark ? const Color(0xFF353537) : const Color(0xFFE5E5EA);
    final subtle =
        isDark ? const Color(0xFF8E8E93) : const Color(0xFF6E6E73);

    return Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          onChanged: onChanged,
          isExpanded: true,
          borderRadius: BorderRadius.circular(10),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: subtle,
          ),
          style: TextStyle(
            fontSize: 15,
            color: isDark ? Colors.white : const Color(0xFF1D1D1F),
          ),
          items: items,
        ),
      ),
    );
  }
}

class _BackBtn extends StatelessWidget {
  final VoidCallback onTap;
  const _BackBtn({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? const Color(0xFF1E1E20) : Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDark
                  ? const Color(0xFF2E2E30)
                  : const Color(0xFFE5E5EA),
            ),
          ),
          child: Icon(
            Icons.arrow_back_rounded,
            size: 18,
            color: isDark ? Colors.white : const Color(0xFF1D1D1F),
          ),
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool danger;

  const _IconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = danger
        ? const Color(0xFFE53935)
        : (isDark ? Colors.white : const Color(0xFF1D1D1F));
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isDark ? const Color(0xFF1E1E20) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF2E2E30)
                    : const Color(0xFFE5E5EA),
              ),
            ),
            child: Icon(icon, size: 18, color: fg),
          ),
        ),
      ),
    );
  }
}