import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';
import '../models/daily_stats.dart';
import '../models/weekly_stats_item.dart';
import '../models/notification.dart';
import '../models/user.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:5000';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  Future<Map<String, String>> _authHeaders() async {
    final token = await _getToken();
    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  // AUTH 
  Future<Map<String, dynamic>?> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("token", data["token"]);
      
      // Store user info
      final user = data["user"];
      await prefs.setBool("is_admin", user["is_admin"] ?? false);
      await prefs.setInt("user_id", user["id"]);
      
      return data["user"];
    }
    return null;
  }

  Future<bool> register(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );
    return res.statusCode == 201;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
    await prefs.remove("is_admin");
    await prefs.remove("user_id");
  }
  
  Future<bool> isAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("is_admin") ?? false;
  }

  // PASSWORD RESET
  Future<String?> forgotPassword(String email) async {
    final res = await http.post(
      Uri.parse('$baseUrl/forgot-password'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email}),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data["token"]; // In production, token would be sent via email
    }
    return null;
  }

  Future<bool> resetPassword(String token, String newPassword) async {
    final res = await http.post(
      Uri.parse('$baseUrl/reset-password'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"token": token, "new_password": newPassword}),
    );
    return res.statusCode == 200;
  }

  // HABITS 
  Future<List<Habit>> getHabits() async {
    final headers = await _authHeaders();
    final res = await http.get(Uri.parse('$baseUrl/habits'), headers: headers);

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Habit.fromJson(e)).toList();
    }
    throw Exception("Alışkanlıklar alınamadı");
  }

  Future<bool> createHabit({
    required String title,
    required String? description,
    required int targetValue,
    required String unit,
  }) async {
    final headers = await _authHeaders();
    final res = await http.post(
      Uri.parse('$baseUrl/habits'),
      headers: headers,
      body: jsonEncode({
        "title": title,
        "description": description,
        "target_value": targetValue,
        "unit": unit,
      }),
    );
    return res.statusCode == 201;
  }

  Future<bool> deleteHabit(int id) async {
    final headers = await _authHeaders();
    final res =
        await http.delete(Uri.parse('$baseUrl/habits/$id'), headers: headers);
    return res.statusCode == 200;
  }

  Future<bool> updateHabit({
    required int id,
    required String title,
    required String? description,
    required int targetValue,
    required String unit,
  }) async {
    final headers = await _authHeaders();
    final res = await http.put(
      Uri.parse('$baseUrl/habits/$id'),
      headers: headers,
      body: jsonEncode({
        "title": title,
        "description": description,
        "target_value": targetValue,
        "unit": unit,
      }),
    );
    return res.statusCode == 200;
  }

  // PROGRESS 
  Future<int> getTodayProgress(int habitId) async {
    final headers = await _authHeaders();
    final res = await http.get(
      Uri.parse('$baseUrl/progress/today/$habitId'),
      headers: headers,
    );

    if (res.statusCode == 200) {
      final json = jsonDecode(res.body);
      return json["progress_value"] ?? 0;
    }
    return 0;
  }

  Future<List<int>> getLast7Progress(int habitId) async {
    final headers = await _authHeaders();
    final res = await http.get(
      Uri.parse('$baseUrl/progress/last7/$habitId'),
      headers: headers,
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => e["progress_value"] as int).toList();
    }
    return List.filled(7, 0);
  }

  Future<bool> addProgress(int habitId, int value) async {
    final headers = await _authHeaders();
    final res = await http.post(
      Uri.parse('$baseUrl/progress/add'),
      headers: headers,
      body: jsonEncode({
        "habit_id": habitId,
        "add_value": value,
      }),
    );
    return res.statusCode == 200;
  }

  // STATS 
  Future<DailyStats> getTodayStats() async {
    final headers = await _authHeaders();
    final res =
        await http.get(Uri.parse('$baseUrl/stats/today'), headers: headers);
    return DailyStats.fromJson(jsonDecode(res.body));
  }

  Future<List<WeeklyStatsItem>> getWeeklyStats() async {
    final headers = await _authHeaders();
    final res = await http.get(
      Uri.parse('$baseUrl/stats/weekly/per_habit'),
      headers: headers,
    );

    final List data = jsonDecode(res.body);
    final List<WeeklyStatsItem> result = [];

    for (final habit in data) {
      for (final day in habit["days"]) {
        result.add(
          WeeklyStatsItem(
            habitId: habit["habit_id"],
            title: habit["title"],
            date: day["date"],
            completed: day["progress"],
            total: habit["target"],
          ),
        );
      }
    }
    return result;
  }

  // NOTIFICATIONS
  Future<List<AppNotification>> getNotifications() async {
    final headers = await _authHeaders();
    final res = await http.get(
      Uri.parse('$baseUrl/notifications/'),
      headers: headers,
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => AppNotification.fromJson(e)).toList();
    }
    return [];
  }

  Future<int> getUnreadNotificationsCount() async {
    final headers = await _authHeaders();
    final res = await http.get(
      Uri.parse('$baseUrl/notifications/unread-count'),
      headers: headers,
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data["unread_count"] ?? 0;
    }
    return 0;
  }

  Future<bool> markNotificationAsRead(int notificationId) async {
    final headers = await _authHeaders();
    final res = await http.put(
      Uri.parse('$baseUrl/notifications/$notificationId/read'),
      headers: headers,
    );
    return res.statusCode == 200;
  }

  Future<bool> markAllNotificationsAsRead() async {
    final headers = await _authHeaders();
    final res = await http.put(
      Uri.parse('$baseUrl/notifications/mark-all-read'),
      headers: headers,
    );
    return res.statusCode == 200;
  }

  Future<bool> deleteNotification(int notificationId) async {
    final headers = await _authHeaders();
    final res = await http.delete(
      Uri.parse('$baseUrl/notifications/$notificationId'),
      headers: headers,
    );
    return res.statusCode == 200;
  }

  // ADMIN - Users
  Future<List<User>> getAdminUsers() async {
    final headers = await _authHeaders();
    final res = await http.get(
      Uri.parse('$baseUrl/admin/users'),
      headers: headers,
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => User.fromJson(e)).toList();
    }
    return [];
  }

  // ADMIN - Statistics
  Future<Map<String, dynamic>> getAdminStats() async {
    final headers = await _authHeaders();
    final res = await http.get(
      Uri.parse('$baseUrl/admin/stats'),
      headers: headers,
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    return {};
  }

  // ADMIN - Send Notification
  Future<bool> sendNotificationToUser({
    int? userId,
    required String title,
    required String message,
  }) async {
    final headers = await _authHeaders();
    final res = await http.post(
      Uri.parse('$baseUrl/admin/notifications/send'),
      headers: headers,
      body: jsonEncode({
        if (userId != null) "user_id": userId,
        "title": title,
        "message": message,
      }),
    );
    return res.statusCode == 201;
  }

  // ADMIN - Categories
  Future<List<Map<String, dynamic>>> getCategories() async {
    final headers = await _authHeaders();
    final res = await http.get(
      Uri.parse('$baseUrl/admin/categories'),
      headers: headers,
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.cast<Map<String, dynamic>>();
    }
    return [];
  }

  Future<bool> createCategory({
    required String name,
    String? icon,
    String? color,
  }) async {
    final headers = await _authHeaders();
    final res = await http.post(
      Uri.parse('$baseUrl/admin/categories'),
      headers: headers,
      body: jsonEncode({
        "name": name,
        if (icon != null) "icon": icon,
        if (color != null) "color": color,
      }),
    );
    return res.statusCode == 201;
  }
}
