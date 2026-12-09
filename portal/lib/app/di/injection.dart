// app/di/injection.dart
import 'package:get_it/get_it.dart';
import '../../core/network/api_client.dart';
import '../../features/inventory/data/inventory_api.dart';
import '../../features/inventory/data/inventory_repository_impl.dart';
import '../../features/inventory/domain/repositories/inventory_repository.dart';
import '../../features/inventory/domain/usecases/download_inventory.dart';
import '../../features/inventory/domain/usecases/upload_inventory.dart';
import '../../features/inventory/presentation/blocs/inventory_bloc.dart';
import '../../features/tickets/data/ticket_api.dart';
import '../../features/tickets/data/ticket_repository_impl.dart';
import '../../features/tickets/domain/repositories/ticket_repository.dart';
import '../../features/tickets/domain/usecases/create_ticket.dart';
import '../../features/tickets/domain/usecases/delete_ticket.dart';
import '../../features/tickets/domain/usecases/fetch_ticket.dart';
import '../../features/tickets/domain/usecases/fetch_tickets.dart';
import '../../features/tickets/domain/usecases/filter_sort_tickets.dart';
import '../../features/tickets/domain/usecases/update_ticket_status.dart';
import '../../features/tickets/presentation/blocs/create_ticket/create_ticket_bloc.dart';
import '../../features/tickets/presentation/blocs/ticket_detail/ticket_detail_bloc.dart';
import '../../features/tickets/presentation/blocs/ticket_list/ticket_list_bloc.dart';

final sl = GetIt.instance;

Future<void> initInjection() async {
  // Core
  sl.registerLazySingleton(ApiClient.create);

  // Data
  sl.registerLazySingleton<TicketApi>(() => DioTicketApi(sl()));
  sl.registerLazySingleton<TicketRepository>(() => TicketRepositoryImpl(sl()));

  // UseCases
  sl.registerLazySingleton(() => FetchTickets(sl()));
  sl.registerLazySingleton(() => FetchTicket(sl()));
  sl.registerLazySingleton(() => CreateTicket(sl()));
  sl.registerLazySingleton(() => UpdateTicketStatus(sl()));
  sl.registerLazySingleton(() => DeleteTicket(sl()));
  sl.registerLazySingleton(() => FilterSortTickets());

  // BloC factories (создаются на каждый экран)
  sl.registerFactory(() => CreateTicketBloc(sl()));
  sl.registerFactory(() => TicketListBloc(sl(), sl()));
  sl.registerFactory(() => TicketDetailBloc(sl(), sl(), sl()));

  // Data & Domain
  sl.registerLazySingleton(() => InventoryApi(client: sl(), baseUrl: 'http://localhost:8080'));
  sl.registerLazySingleton<InventoryRepository>(() => InventoryRepositoryImpl(sl()));
  sl.registerLazySingleton(() => DownloadInventory(sl()));
  sl.registerLazySingleton(() => UploadInventory(sl()));

  // BLoC
  sl.registerFactory(() => InventoryBloc(
    downloadInventory: sl(),
    uploadInventory: sl(),
  ));
}