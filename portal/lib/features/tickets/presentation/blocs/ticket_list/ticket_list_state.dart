part of 'ticket_list_bloc.dart';

enum TicketListStatus { initial, loading, success, failure }

class TicketListState extends Equatable {
  final TicketListStatus status;
  final List<Ticket> all;     // Все загруженные заявки
  final List<Ticket> visible; // Отфильтрованные для отображения
  
  final TicketStatus? filter; // Текущий фильтр (null = все)
  final TicketSortOrder sort; // Текущая сортировка
  final String search;        // Текущий поисковый запрос
  
  final String? error;

  const TicketListState({
    this.status = TicketListStatus.initial,
    this.all = const [],
    this.visible = const [],
    this.filter,
    this.sort = TicketSortOrder.newFirst,
    this.search = '',
    this.error,
  });

  TicketListState copyWith({
    TicketListStatus? status,
    List<Ticket>? all,
    List<Ticket>? visible,
    TicketStatus? filter,
    bool clearFilter = false,
    TicketSortOrder? sort,
    String? search,
    String? error,
  }) {
    return TicketListState(
      status: status ?? this.status,
      all: all ?? this.all,
      visible: visible ?? this.visible,
      filter: clearFilter ? null : (filter ?? this.filter),
      sort: sort ?? this.sort,
      search: search ?? this.search,
      error: error,
    );
  }

  @override
  List<Object?> get props =>
      [status, all, visible, filter, sort, search, error];
}