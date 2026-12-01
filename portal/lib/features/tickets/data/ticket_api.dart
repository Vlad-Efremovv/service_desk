import 'package:dio/dio.dart';
import '../../../core/network/api_exception.dart';
import 'models/ticket_model.dart';

abstract interface class TicketApi {
  Future<List<TicketModel>> fetchAll({String? status});
  Future<TicketModel> fetchOne(int id);
  Future<void> create(Map<String, dynamic> body);
  Future<void> updateStatus(int id, Map<String, dynamic> body);
  Future<void> delete(int id);
}

class DioTicketApi implements TicketApi {
  final Dio _dio;

  DioTicketApi(this._dio);

  @override
  Future<List<TicketModel>> fetchAll({String? status}) async {
    try {
      final response = await _dio.get(
        '/api/tickets',
        queryParameters: status != null ? {'status': status} : null,
      );
      
      final list = response.data as List;
      return list
          .map((e) => TicketModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<TicketModel> fetchOne(int id) async {
    try {
      final response = await _dio.get('/api/tickets/$id');
      return TicketModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<void> create(Map<String, dynamic> body) async {
    try {
      await _dio.post('/api/tickets', data: body);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<void> updateStatus(int id, Map<String, dynamic> body) async {
    try {
      await _dio.patch('/api/tickets/$id/status', data: body);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<void> delete(int id) async {
    try {
      await _dio.delete('/api/tickets/$id');
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}