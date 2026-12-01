part of 'ticket_list_bloc.dart';

sealed class TicketListEvent extends Equatable {
  const TicketListEvent();

  @override
  List<Object?> get props => [];
}

/// Событие: загрузить (или обновить) список с сервера
class TicketListLoaded extends TicketListEvent {
  const TicketListLoaded();
}

/// Событие: изменился фильтр по статусу
class TicketListStatusFilterChanged extends TicketListEvent {
  final TicketStatus? status;

  const TicketListStatusFilterChanged(this.status);

  @override
  List<Object?> get props => [status];
}

/// Событие: пользователь ввел текст в поиск
class TicketListSearchChanged extends TicketListEvent {
  final String query;

  const TicketListSearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

/// Событие: изменился порядок сортировки
class TicketListSortChanged extends TicketListEvent {
  final TicketSortOrder sort;

  const TicketListSortChanged(this.sort);

  @override
  List<Object?> get props => [sort];
}