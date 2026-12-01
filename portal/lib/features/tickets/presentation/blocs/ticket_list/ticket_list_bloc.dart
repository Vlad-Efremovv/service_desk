import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portal/features/tickets/domain/entities/ticket.dart';
import 'package:portal/features/tickets/domain/usecases/fetch_tickets.dart';
import 'package:portal/features/tickets/domain/usecases/filter_sort_tickets.dart';

part 'ticket_list_event.dart';
part 'ticket_list_state.dart';

class TicketListBloc extends Bloc<TicketListEvent, TicketListState> {
  final FetchTickets _fetchTickets;
  final FilterSortTickets _filterSort;

  TicketListBloc(this._fetchTickets, this._filterSort)
      : super(const TicketListState()) {
    on<TicketListLoaded>(_onLoad);
    on<TicketListStatusFilterChanged>(_onFilterChanged);
    on<TicketListSearchChanged>(_onSearchChanged);
    on<TicketListSortChanged>(_onSortChanged);
  }

  // ── 1. Загрузка с сервера ──
  Future<void> _onLoad(
    TicketListLoaded event,
    Emitter<TicketListState> emit,
  ) async {
    emit(state.copyWith(status: TicketListStatus.loading, error: null));
    
    try {
      final list = await _fetchTickets();
      
      emit(state.copyWith(
        status: TicketListStatus.success,
        all: list,
        visible: _applyFilterSort(
          input: list,
          status: state.filter,
          search: state.search,
          sort: state.sort,
        ),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: TicketListStatus.failure,
        error: e.toString(),
      ));
    }
  }

  // ── 2. Фильтр по статусу ──
  void _onFilterChanged(
    TicketListStatusFilterChanged event,
    Emitter<TicketListState> emit,
  ) {
    emit(state.copyWith(
      filter: event.status,
      clearFilter: event.status == null,
      visible: _applyFilterSort(
        input: state.all,
        status: event.status,
        search: state.search,
        sort: state.sort,
      ),
    ));
  }

  // ── 3. Поиск ──
  void _onSearchChanged(
    TicketListSearchChanged event,
    Emitter<TicketListState> emit,
  ) {
    emit(state.copyWith(
      search: event.query,
      visible: _applyFilterSort(
        input: state.all,
        status: state.filter,
        search: event.query,
        sort: state.sort,
      ),
    ));
  }

  // ── 4. Сортировка ──
  void _onSortChanged(
    TicketListSortChanged event,
    Emitter<TicketListState> emit,
  ) {
    emit(state.copyWith(
      sort: event.sort,
      visible: _applyFilterSort(
        input: state.all,
        status: state.filter,
        search: state.search,
        sort: event.sort,
      ),
    ));
  }

  // ── Хелпер для вызова UseCase ──
  List<Ticket> _applyFilterSort({
    required List<Ticket> input,
    TicketStatus? status,
    required String search,
    required TicketSortOrder sort,
  }) {
    return _filterSort(
      input: input,
      status: status,
      search: search,
      sort: sort,
    );
  }
}