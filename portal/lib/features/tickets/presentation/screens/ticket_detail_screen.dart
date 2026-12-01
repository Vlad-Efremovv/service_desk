import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:portal/app/di/injection.dart';
import 'package:portal/app/theme/app_colors.dart';
import 'package:portal/core/utils/date_formatter.dart';
import 'package:portal/core/utils/snackbar.dart';
import 'package:portal/core/widgets/desktop_dropdown.dart';
import 'package:portal/core/widgets/desktop_text_field.dart';
import 'package:portal/core/widgets/icon_button_square.dart';
import 'package:portal/core/widgets/labeled_field.dart';
import 'package:portal/core/widgets/theme_toggle_button.dart';
import 'package:portal/features/tickets/domain/entities/ticket.dart';
import 'package:portal/features/tickets/presentation/blocs/ticket_detail/ticket_detail_bloc.dart';
import 'package:portal/features/tickets/presentation/widgets/status_chip.dart';

class TicketDetailScreen extends StatelessWidget {
  final int ticketId;
  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TicketDetailBloc>()..add(TicketDetailLoaded(ticketId)),
      child: const _TicketDetailView(),
    );
  }
}

class _TicketDetailView extends StatefulWidget {
  const _TicketDetailView();

  @override
  State<_TicketDetailView> createState() => _TicketDetailViewState();
}

class _TicketDetailViewState extends State<_TicketDetailView> {
  late TextEditingController _assigneeCtrl;
  late FocusNode _assigneeFocus;

  @override
  void initState() {
    super.initState();
    _assigneeCtrl = TextEditingController();
    _assigneeFocus = FocusNode();
  }

  @override
  void dispose() {
    _assigneeCtrl.dispose();
    _assigneeFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          context.pop(true);
        }
      },
      child: Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: BlocConsumer<TicketDetailBloc, TicketDetailState>(
                listener: (context, state) {
                  if (state.status == TicketDetailStatus.deleted) {
                    context.pop(true);
                    return;
                  }
                  
                  if (state.error != null && state.status != TicketDetailStatus.failure) {
                    showAppSnackBar(context, state.error!, success: false);
                  }

                  if (state.status == TicketDetailStatus.success && state.ticket != null) {
                    if (_assigneeCtrl.text != state.newAssignee && !_assigneeFocus.hasFocus) {
                      _assigneeCtrl.text = state.newAssignee;
                    }
                  }
                },
                builder: (context, state) {
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                        child: Row(
                          children: [
                            IconButtonSquare(icon: Icons.arrow_back_rounded, onTap: () => context.pop(true)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                state.ticket != null ? 'Заявка #${state.ticket!.id}' : 'Заявка',
                                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: c.text),
                                overflow: TextOverflow.ellipsis, // Защита от переполнения
                              ),
                            ),
                            const ThemeToggleButton(),
                            const SizedBox(width: 8),
                            if (state.ticket != null) ...[
                              IconButtonSquare(icon: Icons.refresh_rounded, tooltip: 'Обновить', onTap: () => context.read<TicketDetailBloc>().add(TicketDetailLoaded(state.ticket!.id))),
                              const SizedBox(width: 8),
                              IconButtonSquare(icon: Icons.delete_outline_rounded, tooltip: 'Удалить', danger: true, onTap: () => _confirmDelete(context)),
                            ],
                          ],
                        ),
                      ),
                      Expanded(child: _buildBody(context, state)),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, TicketDetailState state) {
    final c = context.appColors;
    if (state.status == TicketDetailStatus.loading && state.ticket == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == TicketDetailStatus.failure) {
      return Center(child: Text('Ошибка: ${state.error}', style: TextStyle(color: c.danger)));
    }
    
    // Безопасное получение тикета (без оператора !)
    final t = state.ticket;
    if (t == null) return const Center(child: CircularProgressIndicator());

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionTitle('Информация'),
            const SizedBox(height: 12),
            _InfoRow(label: 'Статус', child: StatusChip(t.status)),
            _divider(c.border),
            _InfoRow(label: 'Автор', child: Text(t.author, style: TextStyle(fontSize: 14, color: c.text))),
            _divider(c.border),
            _InfoRow(label: 'Кабинет', child: Text(t.cabinet, style: TextStyle(fontSize: 14, color: c.text))),
            _divider(c.border),
            _InfoRow(label: 'Категория', child: Text(t.category.label, style: TextStyle(fontSize: 14, color: c.text))),
            _divider(c.border),
            _InfoRow(label: 'Срочность', child: Text(t.urgency.label, style: TextStyle(fontSize: 14, color: c.text))),
            _divider(c.border),
            _InfoRow(label: 'Исполнитель', child: Text(t.assignee ?? '—', style: TextStyle(fontSize: 14, color: c.text))),
            if (t.createdAt != null) ...[
              _divider(c.border),
              _InfoRow(label: 'Создана', child: Text(DateFormatter.formatDateTime(t.createdAt!), style: TextStyle(fontSize: 14, color: c.text))),
            ],
          ],
        )),
        const SizedBox(height: 16),
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionTitle('Описание'),
            const SizedBox(height: 8),
            Text(
              t.description?.isNotEmpty == true ? t.description! : 'Не указано',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: t.description?.isNotEmpty == true ? c.text : c.textSecondary,
              ),
            ),
          ],
        )),
        const SizedBox(height: 16),
        _Card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionTitle('Изменить'),
            const SizedBox(height: 16),
            LabeledField(
              label: 'Новый статус',
              child: DesktopDropdown<TicketStatus>(
                value: state.newStatus,
                items: TicketStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.label))).toList(),
                onChanged: (v) {
                  if (v != null) context.read<TicketDetailBloc>().add(TicketDetailStatusChanged(v));
                },
              ),
            ),
            const SizedBox(height: 16),
            LabeledField(
              label: 'Исполнитель',
              child: DesktopTextField(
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
                    onPressed: state.saving || !state.hasChanges ? null : () {
                      context.read<TicketDetailBloc>().add(TicketDetailAssigneeChanged(_assigneeCtrl.text.trim()));
                      context.read<TicketDetailBloc>().add(TicketDetailSaved());
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: c.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: state.saving 
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Сохранить изменения', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ],
        )),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удалить заявку?'),
        content: const Text('Заявка будет удалена безвозвратно.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: context.appColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<TicketDetailBloc>().add(TicketDetailDeleted());
    }
  }

  Widget _divider(Color border) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Container(height: 1, color: border),
      );
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});
  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(c.dark ? 0.25 : 0.04), blurRadius: 20, offset: const Offset(0, 6))],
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
    final c = context.appColors;
    return Text(text.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: c.textSecondary));
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final Widget child;
  const _InfoRow({required this.label, required this.child});
  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 130, child: Text(label, style: TextStyle(fontSize: 14, color: c.textSecondary))),
        const SizedBox(width: 12),
        Expanded(child: child),
      ],
    );
  }
}