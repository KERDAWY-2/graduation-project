import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

const String baseUrl = "http://192.168.137.1:8000";

class ApiService {
  // Register
  static Future<Map<String, dynamic>> register(
      String username, String email, String password, String secondName, String nationalId, String mobile, String address) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "email": email,
        "password": password,
        "second_name": secondName,
        "national_id": nationalId,
        "mobile": mobile,
        "address": address
      }),
    );
    return jsonDecode(response.body);
  }

  // Login
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );
    return jsonDecode(response.body);
  }

  // Get current user
  static Future<Map<String, dynamic>> getMe(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/auth/me"),
      headers: {"Authorization": "Bearer $token"},
    );
    return jsonDecode(response.body);
  }

  // Predict defect from image. Returns the parsed backend response:
  //   { "result": String, "image_b64": String?, "num_detections": int }
  // The home screen reads `image_b64` to show the YOLO-annotated image.
  static Future<Map<String, dynamic>> predict(File imageFile, String token) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseUrl/predict/"),
    );
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    final response = await request.send();
    final body = await response.stream.bytesToString();
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    return {"result": decoded.toString(), "image_b64": null, "num_detections": 0};
  }

  // --- ADMIN ROUTES ---
  
  // Get all users
  static Future<List<dynamic>> getUsers(String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/admin/users"),
      headers: {"Authorization": "Bearer $token"},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      throw Exception("Failed to load users: ${response.statusCode}");
    }
  }

  // Delete user
  static Future<void> deleteUser(int userId, String token) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/admin/users/$userId"),
      headers: {"Authorization": "Bearer $token"},
    );
    if (response.statusCode != 200) {
      throw Exception("Failed to delete user: ${response.statusCode}");
    }
  }

  // --- CHAT ROUTES ---
  static Future<List<dynamic>> getChatHistory(int userId, String token) async {
    final response = await http.get(
      Uri.parse("$baseUrl/chat/history/$userId"),
      headers: {"Authorization": "Bearer $token"},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      throw Exception("Failed to load chat history: ${response.statusCode}");
    }
  }
}
