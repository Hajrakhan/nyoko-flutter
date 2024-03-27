import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:localstorage/localstorage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/status.dart' as status;

class ApiWrapper {
  static final String? _baseUrl = dotenv.env['BASE_URL'];
  static final String? _version = dotenv.env['API_VERSION'];

  static Future<http.Response> get(String path,
      {Map<String, String>? headers, bool isauthenticated = false}) async {
    if (isauthenticated) {
      final LocalStorage storage = LocalStorage('nyoko');
      final token = storage.getItem('token');
      print(token);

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
      print(token);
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
    //file check
    if (body['file'] != null) {
      request.files
          .add(await http.MultipartFile.fromPath('file', body['file']));
    }
    //chck if profile picture is being uploaded
    if (body['profile_photo'] != null) {
      request.files.add(await http.MultipartFile.fromPath(
          'profile_photo', body['profile_photo']));
    }
    //check if cover photo is being uploaded
    if (body['cover_photo'] != null) {
      request.files.add(await http.MultipartFile.fromPath(
          'cover_photo', body['cover_photo']));
    }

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
        headers: headers, body: jsonEncode(body));
  }

  static Future<http.Response> delete(String path,
      {Map<String, String>? headers,
      bool isauthenticated = false,
      Map<String, String>? body}) async {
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
    if (body != null) {
      return await http.delete(Uri.parse(_baseUrl! + _version! + path),
          body: jsonEncode(body), headers: headers);
    } else {
      return await http.delete(Uri.parse(_baseUrl! + _version! + path),
          headers: headers);
    }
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

  //UPDATE PACKAGE WITH MULTIPART //same as create just if the image is null it will not throw an error
  static Future<http.StreamedResponse> updatePackageWithMultipart(String path,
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
        http.MultipartRequest('PUT', Uri.parse(_baseUrl! + _version! + path));
    //cover photo
    if (body['cover_image'] != null && body['cover_image'] != '') {
      request.files.add(await http.MultipartFile.fromPath(
          'cover_image', body['cover_image']));
    }

    //_InternalLinkedHashMap<String, dynamic> convert body to it
    //remove cover photo from body
    body.remove('cover_image');
    var bodyMap = Map<String, String>.from(body);
    request.fields.addAll(bodyMap);
    request.headers.addAll(headers);
    return await request.send();
  }

  //package create with multipart
  static Future<http.StreamedResponse> createPackageWithMultipart(String path,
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
    //cover photo
    if (body['cover_image'] != null &&
        !body['cover_image'].startsWith('http')) {
      request.files.add(await http.MultipartFile.fromPath(
          'cover_image', body['cover_image']));
      body.remove('cover_image');
    }
    //_InternalLinkedHashMap<String, dynamic> convert body to it
    //remove cover photo from body
    // body.remove('cover_image');
    //remove bracket from location_ids
    body['location_ids'] =
        body['location_ids'].toString().replaceAll('[', '').replaceAll(']', '');

    var bodyMap = Map<String, String>.from(body);
    request.fields.addAll(bodyMap);
    request.headers.addAll(headers);
    return await request.send();
  }

  static Future<http.StreamedResponse> becomeaPhotographer(
    String path, {
    Map<String, String>? headers,
    body,
    bool isauthenticated = false,
  }) async {
    if (isauthenticated) {
      final LocalStorage storage = LocalStorage('nyoko');
      final token = storage.getItem('token');
      headers = {
        'Content-Type': 'multipart/form-data',
        'Authorization': 'Bearer $token',
        'Connection': 'keep-alive'
      };
    } else {
      throw Exception('Not authenticated');
    }
    var request =
        http.MultipartRequest('POST', Uri.parse(_baseUrl! + _version! + path));
    //nationalIdCard policeClearance portfolio
    if (body['nationalIdCard'] != null) {
      request.files.add(await http.MultipartFile.fromPath(
          'nationalIdCard', body['nationalIdCard']));
    }
    if (body['policeClearance'] != null) {
      request.files.add(await http.MultipartFile.fromPath(
          'policeClearance', body['policeClearance']));
    }
    if (body['portfolio'] != null) {
      request.files.add(
          await http.MultipartFile.fromPath('portfolio', body['portfolio']));
    }
    //_InternalLinkedHashMap<String, dynamic> convert body to it

    request.headers.addAll(headers);
    return await request.send();
  }

  //upload files to dropbox
  static Future<http.StreamedResponse> uploadDropbox(
    String path, {
    Map<String, String>? headers,
    body,
    bool isauthenticated = false,
  }) async {
    if (isauthenticated) {
      final LocalStorage storage = LocalStorage('nyoko');
      final token = storage.getItem('token');
      headers = {
        'Content-Type': 'multipart/form-data',
        'Authorization': 'Bearer $token',
        'Connection': 'keep-alive'
      };
    } else {
      throw Exception('Not authenticated');
    }
    var request =
        http.MultipartRequest('POST', Uri.parse(_baseUrl! + _version! + path));
    if (body['files'] != null) {
      request.files
          .add(await http.MultipartFile.fromPath('files', body['files']));
    }
    var bodyMap = Map<String, String>.from(body);
    request.fields.addAll(bodyMap);
    request.headers.addAll(headers);
    return await request.send();
  }
}

class WebSocketWrapper {
  static final String? _baseUrl = dotenv.env['WSS_URL'];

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
