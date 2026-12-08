import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiServices {
  static const String _baseUrl = "https://wear-loop-be-system-6fw1zxmvm-nz15.vercel.app/api/v1";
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

  // ==========================================
  // FUNGSI DASAR HTTP (GET, POST, PUT, PATCH, DELETE)
  // ==========================================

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
      final bytes = await imageFile.readAsBytes();

      final fileName = imageFile.name.contains('.')
          ? imageFile.name
          : '${imageFile.name}.jpg';

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: fileName,
        ),
      );
    }

    if (imageDetailFile != null) {
      final bytesDetail = await imageDetailFile.readAsBytes();

      final fileNameDetail = imageDetailFile.name.contains('.')
          ? imageDetailFile.name
          : '${imageDetailFile.name}.jpg';

      request.files.add(
        http.MultipartFile.fromBytes(
          'imageDetail',
          bytesDetail,
          filename: fileNameDetail,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }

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

    if (username != null) request.fields['username'] = username;
    if (email != null) request.fields['email'] = email;
    if (phone != null) request.fields['phone'] = phone;
    if (address != null) request.fields['address'] = address;

    if (imageFile != null) {
      final bytes = await imageFile.readAsBytes();

      final fileName = imageFile.name.contains('.')
          ? imageFile.name
          : '${imageFile.name}.jpg';

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: fileName,
        ),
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

  // ==========================================
  // FUNGSI KHUSUS ORDER (SESUAI BE KAMU)
  // ==========================================

  // 1. Buat Pesanan (Checkout)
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

  // 2. Ambil Riwayat Pesanan (Pembeli)
  static Future<dynamic> getMyOrders() async {
    return await get('/orders/my-orders');
  }

  // 3. Ambil Pesanan Masuk (Penjual)
  static Future<dynamic> getSellerOrders() async {
    return await get('/orders/seller');
  }

  // 4. Detail Pesanan (Bisa Pembeli / Penjual)
  static Future<dynamic> getOrderById(int id) async {
    return await get('/orders/$id');
  }

  // 5. Batalkan Pesanan (Pembeli)
  static Future<dynamic> cancelOrder(int id) async {
    // PATCH biasanya butuh body, jadi kita kirim Map kosong
    return await patch('/orders/$id/cancel', {}); 
  }

  // 6. Konfirmasi Pesanan Diterima (Pembeli)
  static Future<dynamic> completeOrder(int id) async {
    return await patch('/orders/$id/complete', {});
  }

  // 7. Simpan Data Kurir GoSend (Penjual)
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

  // 8. Update Status Pesanan (Penjual - Misal ubah ke "Dikirim")
  static Future<dynamic> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    return await patch('/orders/$orderId/status', {
      'status': status,
    });
  }
}