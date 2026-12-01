part of 'ticket_detail_bloc.dart';

enum TicketDetailStatus { initial, loading, success, failure, deleted }

class TicketDetailState extends Equatable {
  final TicketDetailStatus status;
  final Ticket? ticket; // Исходная заявка с сервера
  
  // Черновик для редактирования
  final TicketStatus? newStatus;
  final String newAssignee;
  
  final bool saving;
  final String? error;

  const TicketDetailState({
    this.status = TicketDetailStatus.initial,
    this.ticket,
    this.newStatus,
    this.newAssignee = '',
    this.saving = false,
    this.error,
  });

  /// Были ли изменения по сравнению с сервером?
  bool get hasChanges {
    if (ticket == null) return false;
    return newStatus != ticket!.status || 
           newAssignee != (ticket!.assignee ?? '');
  }

  TicketDetailState copyWith({
    TicketDetailStatus? status,
    Ticket? ticket,
    TicketStatus? newStatus,
    String? newAssignee,
    bool? saving,
    String? error,
    bool clearError = false,
  }) {
    return TicketDetailState(
      status: status ?? this.status,
      ticket: ticket ?? this.ticket,
      newStatus: newStatus ?? this.newStatus,
      newAssignee: newAssignee ?? this.newAssignee,
      saving: saving ?? this.saving,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props =>
      [status, ticket, newStatus, newAssignee, saving, error];
}