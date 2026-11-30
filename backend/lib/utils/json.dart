import 'dart:convert';
import 'package:shelf/shelf.dart';

Response jsonResponse(Object data, {int status = 200}) => Response(
      status,
      body: jsonEncode(data),
      headers: {
        'content-type': 'application/json; charset=utf-8',
        'Access-Control-Allow-Origin': '*', 
      },
    );

Future<Map<String, dynamic>> readJsonBody(Request req) async {
  final body = await req.readAsString();
  if (body.isEmpty) return {};
  return jsonDecode(body) as Map<String, dynamic>;
}