import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portal/app/di/injection.dart';
import 'package:portal/app/theme/app_colors.dart';
import 'package:portal/core/utils/snackbar.dart';
import 'package:portal/core/widgets/desktop_dropdown.dart';
import 'package:portal/core/widgets/desktop_text_field.dart';
import 'package:portal/core/widgets/labeled_field.dart';
import 'package:portal/core/widgets/primary_button.dart';
import 'package:portal/core/widgets/secondary_button.dart';
import 'package:portal/core/widgets/theme_toggle_button.dart';
import 'package:portal/features/tickets/domain/entities/ticket.dart';
import 'package:portal/features/tickets/presentation/blocs/create_ticket/create_ticket_bloc.dart';

class CreateTicketScreen extends StatelessWidget {
  const CreateTicketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CreateTicketBloc>(),
      child: const _CreateTicketView(),
    );
  }
}

class _CreateTicketView extends StatefulWidget {
  const _CreateTicketView();
  @override
  State<_CreateTicketView> createState() => _CreateTicketViewState();
}

class _CreateTicketViewState extends State<_CreateTicketView> {
  final _formKey = GlobalKey<FormState>();
  final _authorCtrl = TextEditingController();
  final _cabinetCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _authorFocus = FocusNode();
  final _cabinetFocus = FocusNode();
  final _descFocus = FocusNode();

  TicketCategory _category = TicketCategory.pc;
  TicketUrgency _urgency = TicketUrgency.normal;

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

  void _clearForm() {
    _authorCtrl.clear();
    _cabinetCtrl.clear();
    _descCtrl.clear();
    setState(() {
      _category = TicketCategory.pc;
      _urgency = TicketUrgency.normal;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: BlocConsumer<CreateTicketBloc, CreateTicketState>(
                    listener: (context, state) {
                      if (state is CreateTicketSuccess) {
                        _clearForm();
                        showAppSnackBar(context, 'Заявка создана', success: true);
                      }
                      if (state is CreateTicketFailure) {
                        showAppSnackBar(context, state.message, success: false);
                      }
                    },
                    builder: (context, state) {
                      final isLoading = state is CreateTicketLoading;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Новая заявка', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: c.text)),
                          const SizedBox(height: 6),
                          Text('Опишите проблему — мы свяжемся с вами.', style: TextStyle(fontSize: 15, color: c.textSecondary)),
                          const SizedBox(height: 28),
                          Container(
                            decoration: BoxDecoration(
                              color: c.card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: c.border),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(c.dark ? 0.3 : 0.04), blurRadius: 24, offset: const Offset(0, 8))],
                            ),
                            padding: const EdgeInsets.all(28),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  LabeledField(
                                    label: 'ФИО',
                                    child: DesktopTextField(
                                      controller: _authorCtrl,
                                      focusNode: _authorFocus,
                                      hint: 'Иванов Иван Иванович',
                                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Введите ФИО' : null,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  LabeledField(
                                    label: 'Кабинет',
                                    child: DesktopTextField(
                                      controller: _cabinetCtrl,
                                      focusNode: _cabinetFocus,
                                      hint: '301',
                                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Введите кабинет' : null,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: LabeledField(
                                          label: 'Категория',
                                          child: DesktopDropdown<TicketCategory>(
                                            value: _category,
                                            items: TicketCategory.values.map((e) => DropdownMenuItem(value: e, child: Text(e.label))).toList(),
                                            onChanged: (v) => setState(() => _category = v!),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: LabeledField(
                                          label: 'Срочность',
                                          child: DesktopDropdown<TicketUrgency>(
                                            value: _urgency,
                                            items: TicketUrgency.values.map((e) => DropdownMenuItem(value: e, child: Text(e.label))).toList(),
                                            onChanged: (v) => setState(() => _urgency = v!),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  LabeledField(
                                    label: 'Описание',
                                    optional: true,
                                    child: DesktopTextField(
                                      controller: _descCtrl,
                                      focusNode: _descFocus,
                                      hint: 'Что случилось, что уже пробовали...',
                                      maxLines: 4,
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  Row(
                                    children: [
                                      Icon(Icons.lock_outline, size: 14, color: c.textSecondary),
                                      const SizedBox(width: 6),
                                      Text('Данные защищены', style: TextStyle(fontSize: 13, color: c.textSecondary)),
                                      const Spacer(),
                                      SecondaryButton(
                                        label: 'Очистить',
                                        onTap: isLoading ? null : _clearForm,
                                      ),
                                      const SizedBox(width: 12),
                                      PrimaryButton(
                                        label: 'Отправить',
                                        loading: isLoading,
                                        onTap: isLoading ? null : () {
                                          if (!_formKey.currentState!.validate()) return;
                                          HapticFeedback.lightImpact();
                                          context.read<CreateTicketBloc>().add(
                                            CreateTicketSubmitted(
                                              author: _authorCtrl.text.trim(),
                                              cabinet: _cabinetCtrl.text.trim(),
                                              category: _category,
                                              urgency: _urgency,
                                              description: _descCtrl.text.trim(),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            const Positioned(
              top: 24,
              right: 24,
              child: ThemeToggleButton(),
            ),
          ],
        ),
      ),
    );
  }
}