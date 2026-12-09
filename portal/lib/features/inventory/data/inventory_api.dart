import 'dart:typed_data';
import 'package:http/http.dart' as http;

class InventoryApi {
  final http.Client client;
  final String baseUrl;

  InventoryApi({required this.client, required this.baseUrl});

  Future<Uint8List> download() async {
    final response = await client.get(Uri.parse('$baseUrl/api/inventory'));
    if (response.statusCode == 200) {
      return response.bodyBytes;
    }
    throw Exception('Ошибка скачивания: ${response.statusCode}');
  }

  Future<void> upload(Uint8List bytes) async {
    final response = await client.post(
      Uri.parse('$baseUrl/api/inventory'),
      headers: {'Content-Type': 'application/octet-stream'},
      body: bytes,
    );
    if (response.statusCode != 200) {
      throw Exception('Ошибка загрузки: ${response.statusCode}');
    }
  }
}