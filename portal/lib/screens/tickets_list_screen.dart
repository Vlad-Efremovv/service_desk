import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/ticket.dart';
import '../services/ticket_api.dart';
import '../widgets/ticket_card.dart';
import '../widgets/filter_bar.dart';

class TicketsListScreen extends StatefulWidget {
  const TicketsListScreen({super.key});
  @override
  State<TicketsListScreen> createState() => _TicketsListScreenState();
}

class _TicketsListScreenState extends State<TicketsListScreen> {
  final _api = TicketApi();
  List<Ticket> _all = [];
  bool _loading = true;
  String? _error;
  TicketStatus? _statusFilter;
  String _sortOrder = 'new_first';
  String _search = '';
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _api.fetchAll();
      if (!mounted) return;
      setState(() {
        _all = list;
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

  List<Ticket> get _visible {
    var list = _all.where((t) {
      if (_statusFilter != null && t.status != _statusFilter) return false;
      if (_search.isNotEmpty) {
        final q = _search.toLowerCase();
        if (!t.author.toLowerCase().contains(q) &&
            !t.cabinet.toLowerCase().contains(q) &&
            !t.id.toString().contains(q)) return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      switch (_sortOrder) {
        case 'urgency':
          const w = {'high': 0, 'normal': 1, 'low': 2};
          return (w[a.urgency] ?? 1).compareTo(w[b.urgency] ?? 1);
        case 'old_first':
          return (a.createdAt ?? DateTime(2000))
              .compareTo(b.createdAt ?? DateTime(2000));
        case 'new_first':
        default:
          final ad = a.createdAt, bd = b.createdAt;
          if (ad != null && bd != null) return bd.compareTo(ad);
          return b.id.compareTo(a.id);
      }
    });
    return list;
  }

  Future<void> _openDetail(Ticket t) async {
    await context.push('/admin/ticket/${t.id}');
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF161618) : const Color(0xFFF5F5F7);
    final cardBg = isDark ? const Color(0xFF1E1E20) : Colors.white;
    final border = isDark ? const Color(0xFF2E2E30) : const Color(0xFFE5E5EA);
    final subtle =
        isDark ? const Color(0xFF8E8E93) : const Color(0xFF6E6E73);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Заголовок ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Заявки',
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF1D1D1F),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Всего: ${_all.length} · Показано: ${_visible.length}',
                              style: TextStyle(fontSize: 14, color: subtle),
                            ),
                          ],
                        ),
                      ),
                      _IconBtn(
                        icon: Icons.refresh_rounded,
                        tooltip: 'Обновить',
                        onTap: _load,
                      ),
                    ],
                  ),
                ),

                // ── Поиск ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: border),
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) =>
                          setState(() => _search = v.trim()),
                      style: TextStyle(
                        fontSize: 14,
                        color:
                            isDark ? Colors.white : const Color(0xFF1D1D1F),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Поиск по автору, кабинету или ID…',
                        hintStyle:
                            TextStyle(fontSize: 14, color: subtle),
                        prefixIcon: Icon(Icons.search_rounded,
                            size: 18, color: subtle),
                        suffixIcon: _search.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.close_rounded,
                                    size: 16, color: subtle),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _search = '');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ),

                // ── Фильтры ──
                FilterBar(
                  selected: _statusFilter,
                  onChanged: (v) => setState(() => _statusFilter = v),
                  sortOrder: _sortOrder,
                  onSortChanged: (v) => setState(() => _sortOrder = v),
                ),

                // ── Список ──
                Expanded(child: _buildBody()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
            Icon(Icons.error_outline_rounded,
                size: 48, color: Colors.red.shade400),
            const SizedBox(height: 12),
            const Text('Ошибка загрузки',
                style: TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: subtle),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    final list = _visible;
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_rounded, size: 48, color: subtle),
            const SizedBox(height: 12),
            Text(
              'Заявок нет',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF1D1D1F),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Попробуй изменить фильтры или поиск',
              style: TextStyle(fontSize: 14, color: subtle),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        itemCount: list.length,
        itemBuilder: (_, i) => TicketCard(
          ticket: list[i],
          onTap: () => _openDetail(list[i]),
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _IconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
            child: Icon(
              icon,
              size: 18,
              color: isDark ? Colors.white : const Color(0xFF1D1D1F),
            ),
          ),
        ),
      ),
    );
  }
}