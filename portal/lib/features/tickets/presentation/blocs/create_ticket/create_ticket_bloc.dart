import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portal/features/tickets/domain/entities/ticket.dart';
import 'package:portal/features/tickets/domain/usecases/create_ticket.dart';

part 'create_ticket_event.dart';
part 'create_ticket_state.dart';

class CreateTicketBloc extends Bloc<CreateTicketEvent, CreateTicketState> {
  final CreateTicket _createTicket;

  CreateTicketBloc(this._createTicket) : super(CreateTicketInitial()) {
    on<CreateTicketSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    CreateTicketSubmitted event,
    Emitter<CreateTicketState> emit,
  ) async {
    emit(CreateTicketLoading());

    try {
      await _createTicket(
        author: event.author,
        cabinet: event.cabinet,
        category: event.category,
        urgency: event.urgency,
        description: event.description,
      );
      
      emit(CreateTicketSuccess());
    } catch (e) {
      emit(CreateTicketFailure(e.toString()));
    }
  }
}