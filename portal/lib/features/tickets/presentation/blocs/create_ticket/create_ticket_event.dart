part of 'create_ticket_bloc.dart';

sealed class CreateTicketEvent extends Equatable {
  const CreateTicketEvent();

  @override
  List<Object?> get props => [];
}

/// Событие: пользователь нажал "Отправить"
class CreateTicketSubmitted extends CreateTicketEvent {
  final String author;
  final String cabinet;
  final TicketCategory category;
  final TicketUrgency urgency;
  final String? description;

  const CreateTicketSubmitted({
    required this.author,
    required this.cabinet,
    required this.category,
    required this.urgency,
    this.description,
  });

  @override
  List<Object?> get props => [author, cabinet, category, urgency, description];
}