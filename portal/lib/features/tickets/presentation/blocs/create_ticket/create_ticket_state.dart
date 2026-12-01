part of 'create_ticket_bloc.dart';

sealed class CreateTicketState extends Equatable {
  const CreateTicketState();

  @override
  List<Object?> get props => [];
}

/// Начальное состояние (форма пустая)
class CreateTicketInitial extends CreateTicketState {}

/// Идет отправка на сервер (крутится спиннер на кнопке)
class CreateTicketLoading extends CreateTicketState {}

/// Заявка успешно создана
class CreateTicketSuccess extends CreateTicketState {}

/// Ошибка при создании (например, сервер недоступен)
class CreateTicketFailure extends CreateTicketState {
  final String message;

  const CreateTicketFailure(this.message);

  @override
  List<Object?> get props => [message];
}