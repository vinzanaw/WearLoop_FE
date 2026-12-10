import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiServices {
  static const String _baseUrl = "https://wear-loop-be-f10.vercel.app/api/v1";

  static const String _tokenKey = "token";
  static const String _userIdKey = "user_id";
  static const String _usernameKey = "username";
  static const String _emailKey = "email";
  static const String _roleKey = "role";
  static const String _statusKey = "status";
  static const String _imageUrlKey = "image_url";

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> saveUserData({
    required int id,
    required String username,
    required String email,
    required String role,
    required String status,
    String? imageUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_userIdKey, id);
    await prefs.setString(_usernameKey, username);
    await prefs.setString(_emailKey, email);
    await prefs.setString(_roleKey, role);
    await prefs.setString(_statusKey, status);

    if (imageUrl != null && imageUrl.isNotEmpty) {
      await prefs.setString(_imageUrlKey, imageUrl);
    } else {
      await prefs.remove(_imageUrlKey);
    }
  }

  static Future<Map<String, dynamic>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      "token": prefs.getString(_tokenKey),
      "id": prefs.getInt(_userIdKey),
      "username": prefs.getString(_usernameKey),
      "email": prefs.getString(_emailKey),
      "role": prefs.getString(_roleKey),
      "status": prefs.getString(_statusKey),
      "imageUrl": prefs.getString(_imageUrlKey),
    };
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<Map<String, String>> _headers() async {
    final token = await getToken();

    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  static dynamic _handleResponse(http.Response response) {
    dynamic body;

    try {
      if (response.body.isNotEmpty) {
        body = jsonDecode(response.body);
      }
    } catch (e) {
      final content = response.body;
      final preview = content.substring(
        0,
        content.length > 200 ? 200 : content.length,
      );

      throw Exception(
        'Server tidak mengirim JSON. '
        'Status: ${response.statusCode}. '
        'Respons: $preview',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final message = body is Map
        ? (body['message'] ?? body['error'])
        : null;

    throw Exception(
      message ?? 'Server error: ${response.statusCode}',
    );
  }

  // Mendeteksi tipe gambar secara otomatis
  static Future<void> _addImageFile({
    required http.MultipartRequest request,
    required String fieldName,
    required dynamic imageFile,
  }) async {
    final bytes = await imageFile.readAsBytes();

    final mimeType = lookupMimeType(
      imageFile.name,
      headerBytes: bytes,
    ) ?? imageFile.mimeType ?? 'image/jpeg';

    final mimeParts = mimeType.split('/');

    if (mimeParts.length != 2 || mimeParts[0] != 'image') {
      throw Exception('File yang dipilih bukan gambar');
    }

    String fileName = imageFile.name;

    if (!fileName.contains('.')) {
      fileName = '$fileName.${mimeParts[1]}';
    }

    print("=== UPLOAD IMAGE ===");
    print("File Name: $fileName");
    print("MIME Type: $mimeType");
    print("Field Name: $fieldName");
    print("File Size: ${bytes.length} bytes");

    request.files.add(
      http.MultipartFile.fromBytes(
        fieldName,
        bytes,
        filename: fileName,
        contentType: MediaType(
          mimeParts[0],
          mimeParts[1],
        ),
      ),
    );
  }

  static Future<dynamic> get(String endpoint) async {
    final response = await http.get(
      Uri.parse("$_baseUrl$endpoint"),
      headers: await _headers(),
    );

    return _handleResponse(response);
  }

  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      Uri.parse("$_baseUrl$endpoint"),
      headers: await _headers(),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  static Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      Uri.parse("$_baseUrl$endpoint"),
      headers: await _headers(),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  static Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.patch(
      Uri.parse("$_baseUrl$endpoint"),
      headers: await _headers(),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  static Future<dynamic> delete(String endpoint) async {
    final response = await http.delete(
      Uri.parse("$_baseUrl$endpoint"),
      headers: await _headers(),
    );

    return _handleResponse(response);
  }

  // Upload produk
  static Future<dynamic> uploadProduct({
    required String endpoint,
    required String method,
    required Map<String, String> data,
    dynamic imageFile,
    dynamic imageDetailFile,
  }) async {
    final token = await getToken();

    var request = http.MultipartRequest(
      method,
      Uri.parse("$_baseUrl$endpoint"),
    );

    request.headers.addAll({
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    });

    request.fields.addAll(data);

    if (imageFile != null) {
      await _addImageFile(
        request: request,
        fieldName: 'image',
        imageFile: imageFile,
      );
    }

    if (imageDetailFile != null) {
      await _addImageFile(
        request: request,
        fieldName: 'imageDetail',
        imageFile: imageDetailFile,
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }

  // Update profile dan foto profil
  static Future<dynamic> updateProfile({
    String? username,
    String? email,
    String? phone,
    String? address,
    dynamic imageFile,
  }) async {
    final token = await getToken();

    var request = http.MultipartRequest(
      'PUT',
      Uri.parse("$_baseUrl/user/profile"),
    );

    request.headers.addAll({
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    });

    if (username != null) {
      request.fields['username'] = username;
    }

    if (email != null) {
      request.fields['email'] = email;
    }

    if (phone != null) {
      request.fields['phone'] = phone;
    }

    if (address != null) {
      request.fields['address'] = address;
    }

    if (imageFile != null) {
      await _addImageFile(
        request: request,
        fieldName: 'image',
        imageFile: imageFile,
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }

  static Future<dynamic> getSellerStore(int sellerId) async {
    return await get('/products/seller/$sellerId');
  }

  static Future<dynamic> createReport({
    required int reportedUserId,
    required String description,
  }) async {
    return await post('/reports', {
      'reportedUserId': reportedUserId,
      'description': description,
    });
  }

  static Future<dynamic> createOrder({
    required int productId,
    required String recipientName,
    required String phone,
    required String shippingAddress,
    required String shippingMethod,
    required String paymentMethod,
  }) async {
    return await post('/orders', {
      'productId': productId,
      'recipientName': recipientName,
      'phone': phone,
      'shippingAddress': shippingAddress,
      'shippingMethod': shippingMethod,
      'paymentMethod': paymentMethod,
    });
  }

  static Future<dynamic> getMyOrders() async {
    return await get('/orders/my-orders');
  }

  static Future<dynamic> getSellerOrders() async {
    return await get('/orders/seller');
  }

  static Future<dynamic> getOrderById(int id) async {
    return await get('/orders/$id');
  }

  static Future<dynamic> cancelOrder(int id) async {
    return await patch('/orders/$id/cancel', {});
  }

  static Future<dynamic> completeOrder(int id) async {
    return await patch('/orders/$id/complete', {});
  }

  static Future<dynamic> updateCourier({
    required int orderId,
    required String courierName,
    required String courierPhone,
    required String courierPlate,
  }) async {
    return await patch('/orders/$orderId/courier', {
      'courierName': courierName,
      'courierPhone': courierPhone,
      'courierPlate': courierPlate,
    });
  }

  static Future<dynamic> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    return await patch('/orders/$orderId/status', {
      'status': status,
    });
  }
}