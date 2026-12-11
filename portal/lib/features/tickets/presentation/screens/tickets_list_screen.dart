import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:portal/app/di/injection.dart';
import 'package:portal/app/theme/app_colors.dart';
import 'package:portal/core/utils/snackbar.dart';
import 'package:portal/core/widgets/icon_button_square.dart';
import 'package:portal/core/widgets/theme_toggle_button.dart';
import 'package:portal/features/tickets/presentation/blocs/ticket_list/ticket_list_bloc.dart';
import 'package:portal/features/tickets/presentation/widgets/filter_bar.dart';
import 'package:portal/features/tickets/presentation/widgets/ticket_card.dart';
import 'dart:async';

class TicketsListScreen extends StatelessWidget {
  const TicketsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TicketListBloc>()..add(const TicketListLoaded()),
      child: const _TicketsListView(),
    );
  }
}

class _TicketsListView extends StatefulWidget {
  const _TicketsListView();

  @override
  State<_TicketsListView> createState() => _TicketsListViewState();
}

class _TicketsListViewState extends State<_TicketsListView> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      if (mounted) {
        context.read<TicketListBloc>().add(const TicketListLoaded());
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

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
          'Заявки',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 24,
            color: c.text,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: BlocConsumer<TicketListBloc, TicketListState>(
              listener: (context, state) {
                if (state.status == TicketListStatus.failure) {
                  showAppSnackBar(context, state.error ?? 'Ошибка', success: false);
                }
              },
              builder: (context, state) {
                final isBackgroundLoading = state.status == TicketListStatus.loading && state.all.isNotEmpty;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Всего: ${state.all.length} · Показано: ${state.visible.length}', style: TextStyle(fontSize: 14, color: c.textSecondary)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isBackgroundLoading)
                            const Padding(
                              padding: EdgeInsets.all(9.0),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          else
                            IconButtonSquare(
                              icon: Icons.refresh_rounded,
                              tooltip: 'Обновить',
                              onTap: () => context.read<TicketListBloc>().add(const TicketListLoaded()),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Container(
                        height: 42,
                        decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.border)),
                        child: TextField(
                          onChanged: (v) => context.read<TicketListBloc>().add(TicketListSearchChanged(v.trim())),
                          style: TextStyle(fontSize: 14, color: c.text),
                          decoration: InputDecoration(
                            hintText: 'Поиск по автору, кабинету или ID…',
                            hintStyle: TextStyle(fontSize: 14, color: c.textSecondary),
                            prefixIcon: Icon(Icons.search_rounded, size: 18, color: c.textSecondary),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ),
                    FilterBar(
                      selected: state.filter,
                      onChanged: (v) => context.read<TicketListBloc>().add(TicketListStatusFilterChanged(v)),
                      sortOrder: state.sort,
                      onSortChanged: (v) => context.read<TicketListBloc>().add(TicketListSortChanged(v)),
                    ),
                    Expanded(child: _buildList(context, state)),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, TicketListState state) {
    if (state.status == TicketListStatus.loading && state.all.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.visible.isEmpty) {
      final c = context.appColors;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_rounded, size: 48, color: c.textSecondary),
            const SizedBox(height: 12),
            Text('Заявок нет', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.text)),
            const SizedBox(height: 4),
            Text('Попробуйте изменить фильтры или поиск', style: TextStyle(fontSize: 14, color: c.textSecondary)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => context.read<TicketListBloc>().add(const TicketListLoaded()),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        itemCount: state.visible.length,
        itemBuilder: (_, i) => TicketCard(
          ticket: state.visible[i],
          onTap: () async {
            final changed = await context.push<bool>('/admin/tickets/ticket/${state.visible[i].id}');
            if (changed == true && context.mounted) {
              context.read<TicketListBloc>().add(const TicketListLoaded());
            }
          },
        ),
      ),
    );
  }
}