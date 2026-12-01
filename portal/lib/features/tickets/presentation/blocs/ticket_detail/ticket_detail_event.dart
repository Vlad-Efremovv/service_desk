part of 'ticket_detail_bloc.dart';

sealed class TicketDetailEvent extends Equatable {
  const TicketDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Событие: экран открылся, нужно загрузить данные
class TicketDetailLoaded extends TicketDetailEvent {
  final int id;

  const TicketDetailLoaded(this.id);

  @override
  List<Object?> get props => [id];
}

/// Событие: пользователь выбрал новый статус в дропдауне
class TicketDetailStatusChanged extends TicketDetailEvent {
  final TicketStatus status;

  const TicketDetailStatusChanged(this.status);

  @override
  List<Object?> get props => [status];
}

/// Событие: пользователь ввел имя исполнителя
class TicketDetailAssigneeChanged extends TicketDetailEvent {
  final String assignee;

  const TicketDetailAssigneeChanged(this.assignee);

  @override
  List<Object?> get props => [assignee];
}

/// Событие: нажата кнопка "Сохранить изменения"
class TicketDetailSaved extends TicketDetailEvent {}

/// Событие: пользователь подтвердил удаление
class TicketDetailDeleted extends TicketDetailEvent {}