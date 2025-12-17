import 'dart:convert';
import 'dart:typed_data';
// import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:localstorage/localstorage.dart';
import 'package:path/path.dart' as p;
import 'package:qpc/Utils/consts/env_file.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:http_parser/http_parser.dart';

class ApiWrapper {
  static final String? _baseUrl = envConsts().BASE_URL;
  static final String? _version = envConsts().API_VERSION;

  static Future<http.Response> get(String path,
      {Map<String, String>? headers,
      bool isauthenticated = false,
      String? token1}) async {
    // final String? baseUrl = dotenv.env['BASE_URL'];
    // final String? version = dotenv.env['API_VERSION'];

    final String? baseUrl = envConsts().BASE_URL;
    final String? version = envConsts().API_VERSION;

    if (isauthenticated) {
      final LocalStorage storage = LocalStorage('nyoko');
      final token = token1 ?? storage.getItem('token');

      headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      };
    } else {
      headers = {
        'Content-Type': 'application/json',
      };
    }
    return await http.get(Uri.parse(baseUrl! + version! + path),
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

    body['portfolio_images'] = body['portfolio_images']
        .toString()
        .replaceAll('[', '')
        .replaceAll(']', '');
    body.remove('cover_image');
    var bodyMap = Map<String, String>.from(body);
    request.fields.addAll(bodyMap);
    request.headers.addAll(headers);
    return await request.send();
  }

  static Future<http.StreamedResponse> updatePackageWithWeb(
      String path, Uint8List? imageBytes,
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
      request.files.add(http.MultipartFile.fromBytes(
        "cover_image",
        imageBytes!,
        filename: 'image_${DateTime.now().millisecondsSinceEpoch}.png',
        contentType: MediaType(
          'image',
          'jpg',
        ),
      ));
    }

    body['related_images'] = body['related_images']
        .toString()
        .replaceAll('[', '')
        .replaceAll(']', '');

    body.remove('cover_image');
    var bodyMap = Map<String, String>.from(body);
    request.fields.addAll(bodyMap);
    request.headers.addAll(headers);
    return await request.send();
  }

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

    body['location_ids'] =
        body['location_ids'].toString().replaceAll('[', '').replaceAll(']', '');
    body['portfolio_images'] = body['portfolio_images']
        .toString()
        .replaceAll('[', '')
        .replaceAll(']', '');

    var bodyMap = Map<String, String>.from(body);
    request.fields.addAll(bodyMap);
    request.headers.addAll(headers);
    return await request.send();
  }

//package create with multipart
  static Future<http.StreamedResponse> createPackageWithWeb(
      String path, Uint8List imageBytes,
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

    request.files.add(http.MultipartFile.fromBytes(
      "cover_image",
      imageBytes,
      filename: 'image_${DateTime.now().millisecondsSinceEpoch}.png',
      contentType: MediaType(
        'image',
        'jpg',
      ),
    ));

    body['location_ids'] =
        body['location_ids'].toString().replaceAll('[', '').replaceAll(']', '');
    body['portfolio_images'] = body['portfolio_images']
        .toString()
        .replaceAll('[', '')
        .replaceAll(']', '');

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
    if (body['chat_id'] != null) {
      request.fields['chat_id'] = body['chat_id'].toString();
    }

    if (body['id_card'] != null) {
      request.files
          .add(await http.MultipartFile.fromPath('id_card', body['id_card']));
    }

    if (body['pdf_portfolio'] != null) {
      request.files.add(await http.MultipartFile.fromPath(
          'pdf_portfolio', body['pdf_portfolio']));
    }
    if (body['file'] != null) {
      request.files
          .add(await http.MultipartFile.fromPath('file', body['file']));
    }
    //_InternalLinkedHashMap<String, dynamic> convert body to it
    print(body);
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

  static Future<http.StreamedResponse> uploadImageByUint8(
    String path, {
    required Uint8List imagesBytes,
    Map<String, String>? headers,
    String? fieldName,
    body,
    imageName,
    bool isauthenticated = false,
    bool isFile = false,
  }) async {
    var request =
        http.MultipartRequest('POST', Uri.parse(_baseUrl! + _version! + path));

    final LocalStorage storage = LocalStorage('nyoko');
    final token = storage.getItem('token');
    headers = {
      'Content-Type': 'multipart/form-data',
      'Authorization': 'Bearer $token',
      'Connection': 'keep-alive'
    };

    request.files.add(http.MultipartFile.fromBytes(
      fieldName!,
      imagesBytes,
      filename: imageName,
      contentType: isFile
          ? MediaType(
              'file',
              'pdf',
            )
          : MediaType(
              'image',
              'jpg',
            ),
    ));
    if (body != null) {
      var bodyMap = Map<String, String>.from(body);
      request.fields.addAll(bodyMap);
    }
    request.headers.addAll(headers);
    return await request.send();
  }

  // Upload multiple images for map location submission
  static Future<http.StreamedResponse> uploadMapLocationImages(
    String path, {
    required List<XFile> imageFiles,
    XFile? videoFile,
    Map<String, String>? headers,
    Map<String, dynamic>? body,
    bool isauthenticated = false,
  }) async {
    var request =
        http.MultipartRequest('POST', Uri.parse(_baseUrl! + _version! + path));

    // Set headers based on authentication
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
        'Connection': 'keep-alive'
      };
    }

    // Add all image files
    for (var imageFile in imageFiles) {
      request.files.add(await http.MultipartFile.fromPath(
        'files', // Field name as expected by the API
        imageFile.path,
        contentType: MediaType('image', 'jpeg'),
      ));
    }
    if (videoFile != null) {
      final extension = p.extension(videoFile.path).replaceFirst('.', '');
      final videoSubtype =
          extension.isNotEmpty ? extension.toLowerCase() : 'mp4';
      request.files.add(await http.MultipartFile.fromPath(
        'video',
        videoFile.path,
        contentType: MediaType('video', videoSubtype),
      ));
    }

    // Add other form fields
    if (body != null) {
      body.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });
    }

    request.headers.addAll(headers);
    return await request.send();
  }

  // Upload video using Videos API
  static Future<http.StreamedResponse> uploadVideo({
    required XFile videoFile,
    XFile? thumbnail,
    String? title,
    String? description,
    String? locationId,
    String? locationName,
    String? locationLatitude,
    String? locationLongitude,
    String? customerEmail,
    bool isauthenticated = true,
  }) async {
    var request = http.MultipartRequest(
        'POST', Uri.parse(_baseUrl! + _version! + '/videos/upload/'));

    // Set headers based on authentication
    Map<String, String> headers;
    if (isauthenticated) {
      final LocalStorage storage = LocalStorage('nyoko');
      final token = storage.getItem('token');
      headers = {
        'Content-Type': 'multipart/form-data',
        'Authorization': 'Bearer $token',
        'Connection': 'keep-alive'
      };
    } else {
      throw Exception('Video upload requires authentication');
    }

    // Add video file
    final extension = p.extension(videoFile.path).replaceFirst('.', '');
    final videoSubtype = extension.isNotEmpty ? extension.toLowerCase() : 'mp4';

    // Generate a filename that's within the 100 character limit
    final originalFilename = p.basename(videoFile.path);
    String filename;
    if (originalFilename.length > 100) {
      // Truncate filename while preserving extension
      final extLength =
          extension.isNotEmpty ? extension.length + 1 : 0; // +1 for dot
      final maxBaseLength = 100 - extLength;
      final baseName = originalFilename.substring(0, maxBaseLength);
      filename = extension.isNotEmpty ? '$baseName.$extension' : baseName;
    } else {
      filename = originalFilename;
    }

    request.files.add(await http.MultipartFile.fromPath(
      'video_file',
      videoFile.path,
      filename: filename,
      contentType: MediaType('video', videoSubtype),
    ));

    // Add thumbnail if provided
    if (thumbnail != null) {
      final thumbExtension = p.extension(thumbnail.path).replaceFirst('.', '');
      final thumbSubtype =
          thumbExtension.isNotEmpty ? thumbExtension.toLowerCase() : 'jpg';

      // Generate a filename that's within the 100 character limit
      final originalThumbFilename = p.basename(thumbnail.path);
      String thumbFilename;
      if (originalThumbFilename.length > 100) {
        // Truncate filename while preserving extension
        final extLength = thumbExtension.isNotEmpty
            ? thumbExtension.length + 1
            : 0; // +1 for dot
        final maxBaseLength = 100 - extLength;
        final baseName = originalThumbFilename.substring(0, maxBaseLength);
        thumbFilename =
            thumbExtension.isNotEmpty ? '$baseName.$thumbExtension' : baseName;
      } else {
        thumbFilename = originalThumbFilename;
      }

      request.files.add(await http.MultipartFile.fromPath(
        'thumbnail',
        thumbnail.path,
        filename: thumbFilename,
        contentType: MediaType('image', thumbSubtype),
      ));
    }

    // Add optional fields
    if (title != null && title.isNotEmpty) {
      request.fields['title'] = title;
    }
    if (description != null && description.isNotEmpty) {
      request.fields['description'] = description;
    }

    // Add location fields (similar to photo upload)
    if (locationId != null && locationId.isNotEmpty) {
      request.fields['location_id'] = locationId;
    }
    if (locationName != null && locationName.isNotEmpty) {
      request.fields['location_name'] = locationName;
    }
    if (locationLatitude != null && locationLatitude.isNotEmpty) {
      request.fields['location_latitude'] = locationLatitude;
    }
    if (locationLongitude != null && locationLongitude.isNotEmpty) {
      request.fields['location_longitude'] = locationLongitude;
    }
    if (customerEmail != null && customerEmail.isNotEmpty) {
      request.fields['customer_email'] = customerEmail;
    }

    request.headers.addAll(headers);
    return await request.send();
  }

  // Set user interests API
  static Future<http.Response> setUserInterests({
    String? customerEmail,
    String? phoneNumber,
    String? name,
    required List<int> categoryIds,
  }) async {
    final body = {
      if (customerEmail != null && customerEmail.isNotEmpty)
        'customer_email': customerEmail,
      if (phoneNumber != null && phoneNumber.isNotEmpty)
        'phone_number': phoneNumber,
      if (name != null && name.isNotEmpty) 'name': name,
      'category_ids': categoryIds,
    };

    return await ApiWrapper.post('/files/set-user-interests/',
        body: body, isauthenticated: false);
  }

  // Onboarding API
  static Future<http.Response> onboarding({
    required String customerEmail,
    String? name,
    String? phone,
    required List<int> categoryIds,
    String? action,
    String? budget,
    String? startDate,
    String? endDate,
    String? startTime,
    String? endTime,
    int? duration,
    String? spacificInstructions,
    String? caution,
    String? withWho,
  }) async {
    final body = {
      'customer_email': customerEmail,
      if (name != null && name.isNotEmpty) 'name': name,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      'category_ids': categoryIds,
      if (action != null && action.isNotEmpty) 'action': action,
      if (budget != null && budget.isNotEmpty) 'budget': budget,
      if (startDate != null && startDate.isNotEmpty) 'start_date': startDate,
      if (endDate != null && endDate.isNotEmpty) 'end_date': endDate,
      if (startTime != null && startTime.isNotEmpty) 'start_time': startTime,
      if (endTime != null && endTime.isNotEmpty) 'end_time': endTime,
      if (duration != null) 'duration': duration,
      if (spacificInstructions != null && spacificInstructions.isNotEmpty)
        'spacific_instructions': spacificInstructions,
      if (caution != null && caution.isNotEmpty) 'caution': caution,
      if (withWho != null && withWho.isNotEmpty) 'with_who': withWho,
    };

    return await ApiWrapper.post('/files/onboarding/',
        body: body, isauthenticated: false);
  }

  // OTP Verification API
  static Future<http.Response> verifyOtpOnboarding({
    required String email,
    required String otp,
  }) async {
    final body = {
      'email': email,
      'otp': otp,
    };

    return await ApiWrapper.post('/user/verify/otp/',
        body: body, isauthenticated: false);
  }
}

class WebSocketWrapper {
  // static final String? _baseUrl = dotenv.env['WSS_URL'];
  static final String? _baseUrl = envConsts().WSS_URL;
  // static Future<WebSocketChannel> connect(String path) async {
  //   final LocalStorage storage = LocalStorage('nyoko');
  //   final token = storage.getItem('token');
  //   //add token to query params
  //   final queryParams = {'token': token};
  //   final uri = Uri.parse(_baseUrl! + path + '?token=$token');

  //   final uriWithQueryParams = uri.replace(queryParameters: queryParams);
  //   print(uriWithQueryParams);
  //   //dont connect if already connected
  //   return WebSocketChannel.connect(uriWithQueryParams);
  // }

  static Future<WebSocketChannel> connect(String path) async {
    final LocalStorage storage = LocalStorage('nyoko');
    final token = storage.getItem('token');
    //add token to query params
    final queryParams = {'token': token};
    final uri = Uri.parse(_baseUrl! + path);
    final uriWithQueryParams = uri.replace(queryParameters: queryParams);

    //dont connect if already connected
    return WebSocketChannel.connect(uriWithQueryParams);
  }

  static Future<void> close(WebSocketChannel channel) async {
    await channel.sink.close(status.normalClosure);
  }
}
