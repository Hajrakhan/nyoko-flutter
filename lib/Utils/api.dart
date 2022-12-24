import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:localstorage/localstorage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/status.dart' as status;

class ApiWrapper {
  static final String? _baseUrl = 'http://192.168.1.4:8000/api/';
  static final String? _version = dotenv.env['API_VERSION'];

  static Future<http.Response> get(String path,
      {Map<String, String>? headers, bool isauthenticated = false}) async {
    if (isauthenticated) {
      final LocalStorage storage = LocalStorage('nyoko');
      final token = storage.getItem('token');
      headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      };
    } else {
      headers = {
        'Content-Type': 'application/json',
      };
    }
    return await http.get(Uri.parse(_baseUrl! + _version! + path),
        headers: headers);
  }

  static Future<http.Response> post(String path,
      {Map<String, String>? headers,
      body,
      bool isauthenticated = false}) async {
    if (isauthenticated) {
      final LocalStorage storage = LocalStorage('nyoko');
      final token = storage.getItem('token');
      headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      };
    } else {
      headers = {
        'Content-Type': 'application/json',
      };
    }
    return await http.post(Uri.parse(_baseUrl! + _version! + path),
        headers: headers, body: jsonEncode(body));
  }

  static Future<http.StreamedResponse> multipart(String path,
      {Map<String, String>? headers,
      body,
      bool isauthenticated = false}) async {
    if (isauthenticated) {
      final LocalStorage storage = LocalStorage('nyoko');
      final token = storage.getItem('token');
      headers = {
        'Content-Type': 'multipart/form-data',
        'Authorization': 'Bearer $token',
        'Connection': 'keep-alive'
      };
    } else {
      headers = {
        'Content-Type': 'multipart/form-data',
      };
    }
    var request =
        http.MultipartRequest('POST', Uri.parse(_baseUrl! + _version! + path));
    final file = await http.MultipartFile.fromPath('file', body['file']);
    request.files.add(file);
    request.headers.addAll(headers);
    return await request.send();
  }

  static Future<http.Response> put(String path,
      {Map<String, String>? headers,
      body,
      bool isauthenticated = false}) async {
    if (isauthenticated) {
      final LocalStorage storage = LocalStorage('nyoko');
      final token = storage.getItem('token');
      headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      };
    } else {
      headers = {
        'Content-Type': 'application/json',
      };
    }
    return await http.put(Uri.parse(_baseUrl! + _version! + path),
        headers: headers, body: body);
  }

  static Future<http.Response> delete(String path,
      {Map<String, String>? headers, bool isauthenticated = false}) async {
    if (isauthenticated) {
      final LocalStorage storage = LocalStorage('nyoko');
      final token = storage.getItem('token');
      headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      };
    } else {
      headers = {
        'Content-Type': 'application/json',
      };
    }
    return await http.delete(Uri.parse(_baseUrl! + _version! + path),
        headers: headers);
  }

  static Future<http.Response> patch(String path,
      {Map<String, String>? headers,
      body,
      bool isauthenticated = false}) async {
    if (isauthenticated) {
      final LocalStorage storage = LocalStorage('nyoko');
      final token = storage.getItem('token');
      headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      };
    } else {
      headers = {
        'Content-Type': 'application/json',
      };
    }
    return await http.patch(Uri.parse(_baseUrl! + _version! + path),
        headers: headers, body: body);
  }
}

class WebSocketWrapper {
  static final String? _baseUrl = 'ws://192.168.1.4:8000';

  static Future<IOWebSocketChannel> connect(String path) async {
    final LocalStorage storage = LocalStorage('nyoko');
    final token = storage.getItem('token');
    //add token to query params
    final queryParams = {'token': token};
    final uri = Uri.parse(_baseUrl! + path);
    final uriWithQueryParams = uri.replace(queryParameters: queryParams);
    //dont connect if already connected
    return IOWebSocketChannel.connect(uriWithQueryParams);
  }

  static Future<void> close(IOWebSocketChannel channel) async {
    await channel.sink.close(status.goingAway);
  }
}
