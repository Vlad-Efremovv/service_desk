import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/ticket_api.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _api = TicketApi();

  final _authorCtrl = TextEditingController();
  final _cabinetCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  final _authorFocus = FocusNode();
  final _cabinetFocus = FocusNode();
  final _descFocus = FocusNode();

  String _category = 'pc';
  String _urgency = 'normal';
  bool _loading = false;

  @override
  void dispose() {
    _authorCtrl.dispose();
    _cabinetCtrl.dispose();
    _descCtrl.dispose();
    _authorFocus.dispose();
    _cabinetFocus.dispose();
    _descFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.lightImpact();
    setState(() => _loading = true);
    try {
      await _api.create(
        author: _authorCtrl.text.trim(),
        cabinet: _cabinetCtrl.text.trim(),
        category: _category,
        urgency: _urgency,
        description: _descCtrl.text.trim(),
      );
      if (mounted) {
        _authorCtrl.clear();
        _cabinetCtrl.clear();
        _descCtrl.clear();
        setState(() {
          _category = 'pc';
          _urgency = 'normal';
        });
        _toast('Заявка создана', success: true);
      }
    } catch (e) {
      if (mounted) _toast('Ошибка: $e', success: false);
    } finally {
      if (mounted) setState(() => _loading = false);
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF161618) : const Color(0xFFF5F5F7);
    final cardBg = isDark ? const Color(0xFF1E1E20) : Colors.white;
    final border = isDark ? const Color(0xFF2E2E30) : const Color(0xFFE5E5EA);
    final subtle = isDark
        ? const Color(0xFF8E8E93)
        : const Color(0xFF8E8E93);

    return Scaffold(
      backgroundColor: bg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Заголовок ──
                Text(
                  'Новая заявка',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: isDark ? Colors.white : const Color(0xFF1D1D1F),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Опишите проблему — мы свяжемся с вами.',
                  style: TextStyle(fontSize: 15, color: subtle),
                ),
                const SizedBox(height: 28),

                // ── Карточка формы ──
                Container(
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _LabeledField(
                          label: 'ФИО',
                          child: _DesktopTextField(
                            controller: _authorCtrl,
                            focusNode: _authorFocus,
                            hint: 'Иванов Иван Иванович',
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Введите ФИО'
                                    : null,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _LabeledField(
                          label: 'Кабинет',
                          child: _DesktopTextField(
                            controller: _cabinetCtrl,
                            focusNode: _cabinetFocus,
                            hint: '301',
                            validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Введите кабинет'
                                    : null,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Двухколоночный ряд: категория + срочность
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _LabeledField(
                                label: 'Категория',
                                child: _DesktopDropdown(
                                  value: _category,
                                  items: const {
                                    'pc': 'Компьютер / Техника',
                                    'email': 'Почта',
                                    'access': 'Доступы',
                                    'other': 'Другое',
                                  },
                                  onChanged: (v) =>
                                      setState(() => _category = v!),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _LabeledField(
                                label: 'Срочность',
                                child: _DesktopDropdown(
                                  value: _urgency,
                                  items: const {
                                    'low': 'Низкая',
                                    'normal': 'Обычная',
                                    'high': 'Высокая',
                                  },
                                  onChanged: (v) =>
                                      setState(() => _urgency = v!),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                        _LabeledField(
                          label: 'Описание',
                          optional: true,
                          child: _DesktopTextField(
                            controller: _descCtrl,
                            focusNode: _descFocus,
                            hint: 'Что случилось, что уже пробовали...',
                            maxLines: 4,
                          ),
                        ),

                        const SizedBox(height: 28),
                        // ── Нижний ряд: подсказка + кнопка ──
                        Row(
                          children: [
                            Icon(Icons.lock_outline,
                                size: 14, color: subtle),
                            const SizedBox(width: 6),
                            Text(
                              'Данные защищены',
                              style:
                                  TextStyle(fontSize: 13, color: subtle),
                            ),
                            const Spacer(),
                            _SecondaryButton(
                              label: 'Очистить',
                              onTap: _loading
                                  ? null
                                  : () {
                                      _authorCtrl.clear();
                                      _cabinetCtrl.clear();
                                      _descCtrl.clear();
                                      setState(() {
                                        _category = 'pc';
                                        _urgency = 'normal';
                                      });
                                    },
                            ),
                            const SizedBox(width: 12),
                            _PrimaryButton(
                              label: 'Отправить',
                              loading: _loading,
                              onTap: _loading ? null : _submit,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Компоненты ─────────────────────────────

class _LabeledField extends StatelessWidget {
  final String label;
  final bool optional;
  final Widget child;
  const _LabeledField({
    required this.label,
    required this.child,
    this.optional = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtle =
        isDark ? const Color(0xFF8E8E93) : const Color(0xFF6E6E73);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : const Color(0xFF1D1D1F),
              ),
            ),
            if (optional) ...[
              const SizedBox(width: 6),
              Text(
                'необязательно',
                style: TextStyle(fontSize: 12, color: subtle),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

/// Поле в стиле macOS: заливка + тонкая рамка, синий акцент при фокусе.
class _DesktopTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final String? Function(String?)? validator;
  final int maxLines;

  const _DesktopTextField({
    required this.controller,
    required this.focusNode,
    required this.hint,
    this.validator,
    this.maxLines = 1,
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
      child: TextFormField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        validator: widget.validator,
        maxLines: widget.maxLines,
        minLines: 1,
        style: TextStyle(
          fontSize: 15,
          color: isDark ? Colors.white : const Color(0xFF1D1D1F),
        ),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: const TextStyle(
            fontSize: 15,
            color: Color(0xFF8E8E93),
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }
}

/// Выпадающий селектор, стилизованный под macOS-попап.
class _DesktopDropdown extends StatelessWidget {
  final String value;
  final Map<String, String> items;
  final ValueChanged<String?> onChanged;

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

    return Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          onChanged: onChanged,
          isExpanded: true,
          borderRadius: BorderRadius.circular(10),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: isDark ? const Color(0xFF8E8E93) : const Color(0xFF6E6E73),
          ),
          style: TextStyle(
            fontSize: 15,
            color: isDark ? Colors.white : const Color(0xFF1D1D1F),
          ),
          items: items.entries
              .map((e) => DropdownMenuItem(
                    value: e.key,
                    child: Text(e.value),
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onTap;
  const _PrimaryButton({
    required this.label,
    required this.loading,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return AnimatedOpacity(
      opacity: disabled ? 0.5 : 1,
      duration: const Duration(milliseconds: 150),
      child: SizedBox(
        height: 40,
        child: FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF007AFF),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 0,
          ),
          child: loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _SecondaryButton({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 40,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: isDark
              ? const Color(0xFF8E8E93)
              : const Color(0xFF6E6E73),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}