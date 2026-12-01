import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portal/features/tickets/domain/entities/ticket.dart';
import 'package:portal/features/tickets/domain/usecases/delete_ticket.dart';
import 'package:portal/features/tickets/domain/usecases/fetch_ticket.dart';
import 'package:portal/features/tickets/domain/usecases/update_ticket_status.dart';

part 'ticket_detail_event.dart';
part 'ticket_detail_state.dart';

class TicketDetailBloc extends Bloc<TicketDetailEvent, TicketDetailState> {
  final FetchTicket _fetchTicket;
  final UpdateTicketStatus _updateStatus;
  final DeleteTicket _deleteTicket;

  TicketDetailBloc(
    this._fetchTicket,
    this._updateStatus,
    this._deleteTicket,
  ) : super(const TicketDetailState()) {
    on<TicketDetailLoaded>(_onLoad);
    on<TicketDetailStatusChanged>(_onStatusChanged);
    on<TicketDetailAssigneeChanged>(_onAssigneeChanged);
    on<TicketDetailSaved>(_onSave);
    on<TicketDetailDeleted>(_onDelete);
  }

  Future<void> _onLoad(
    TicketDetailLoaded event,
    Emitter<TicketDetailState> emit,
  ) async {
    // Если мы уже загружаемся, не делаем повторный запрос (защита от спама)
    if (state.status == TicketDetailStatus.loading) return;

    emit(state.copyWith(
      status: TicketDetailStatus.loading,
      saving: false, // Сбрасываем флаг сохранения при загрузке
      clearError: true,
    ));
    
    try {
      final ticket = await _fetchTicket(event.id);
      emit(state.copyWith(
        status: TicketDetailStatus.success,
        ticket: ticket,
        newStatus: ticket.status,
        newAssignee: ticket.assignee ?? '',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: TicketDetailStatus.failure,
        error: e.toString(),
      ));
    }
  }

  void _onStatusChanged(
    TicketDetailStatusChanged event,
    Emitter<TicketDetailState> emit,
  ) {
    emit(state.copyWith(newStatus: event.status));
  }

  void _onAssigneeChanged(
    TicketDetailAssigneeChanged event,
    Emitter<TicketDetailState> emit,
  ) {
    emit(state.copyWith(newAssignee: event.assignee));
  }

  Future<void> _onSave(
    TicketDetailSaved event,
    Emitter<TicketDetailState> emit,
  ) async {
    if (state.ticket == null || state.newStatus == null) return;

    emit(state.copyWith(saving: true, clearError: true));

    try {
      await _updateStatus(
        state.ticket!.id,
        state.newStatus!,
        assignee: state.newAssignee,
      );
      
      // После успешного сохранения:
      // 1. Сбрасываем флаг saving
      // 2. Очищаем ошибки
      emit(state.copyWith(saving: false, clearError: true));
      
      // 3. Отправляем запрос на обновление данных
      add(TicketDetailLoaded(state.ticket!.id));
    } catch (e) {
      // Если ошибка, тоже сбрасываем saving, чтобы кнопка разблокировалась
      emit(state.copyWith(
        saving: false,
        error: e.toString(),
      ));
    }
  }

  Future<void> _onDelete(
    TicketDetailDeleted event,
    Emitter<TicketDetailState> emit,
  ) async {
    if (state.ticket == null) return;

    try {
      await _deleteTicket(state.ticket!.id);
      emit(state.copyWith(status: TicketDetailStatus.deleted));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }
}