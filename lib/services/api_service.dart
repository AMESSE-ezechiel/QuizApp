import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'token_service.dart';

class ApiService {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: kIsWeb
        ? 'http://127.0.0.1:8000/api'
        : 'http://10.0.2.2:8000/api', // Android Emulator
    headers: {'Content-Type': 'application/json'},
  ));

  static Future<void> _setToken() async {
    final token = await TokenService.getToken();
    if (token != null && token.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  // ========================= AUTH =========================
  static Future<Response> register(String name, String email, String password, String passwordConfirmation) async {
    return _dio.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
  }

  static Future<Response> login(String email, String password) async {
    return _dio.post('/auth/login', data: {'email': email, 'password': password});
  }

  static Future<Response> logout() async {
    await _setToken();
    return _dio.post('/auth/logout');
  }

  // ========================= USER =========================
  static Future<Map<String, dynamic>> getUser() async {
    await _setToken();
    final response = await _dio.get('/user');
    return response.data['data'] ?? response.data;
  }

  // ========================= STATS =========================
  static Future<Map<String, dynamic>> getUserStats() async {
    await _setToken();
    final response = await _dio.get('/user/stats');
    return response.data['data'] ?? {};
  }

  static Future<Response> addPoints(int points, {int? phaseId}) async {
    await _setToken();
    return _dio.post('/user/stats/add-points', data: {
      'points': points,
      if (phaseId != null) 'phase_id': phaseId
    });
  }

  // ========================= PHASES =========================
  static Future<List<dynamic>> getPhases() async {
    await _setToken();
    final resp = await _dio.get('/phases');
    return resp.data is List ? resp.data : (resp.data['data'] ?? []);
  }

  static Future<Response> createPhase(Map<String, dynamic> data) async {
    await _setToken();
    return _dio.post('/phases', data: data);
  }

  static Future<Response> updatePhase(int id, Map<String, dynamic> data) async {
    await _setToken();
    return _dio.put('/phases/$id', data: data);
  }

  static Future<Response> deletePhase(int id) async {
    await _setToken();
    return _dio.delete('/phases/$id');
  }

  // ========================= THEMES =========================
  static Future<List<dynamic>> getThemesByPhase(int phaseId) async {
    await _setToken();
    final resp = await _dio.get('/themes', queryParameters: {'phase_id': phaseId});
    return resp.data is List ? resp.data : (resp.data['data'] ?? []);
  }

  static Future<Response> createTheme(Map<String, dynamic> data) async {
    await _setToken();
    return _dio.post('/themes', data: data);
  }

  static Future<Response> updateTheme(int id, Map<String, dynamic> data) async {
    await _setToken();
    return _dio.put('/themes/$id', data: data);
  }

  static Future<Response> deleteTheme(int id) async {
    await _setToken();
    return _dio.delete('/themes/$id');
  }

  // ========================= QUESTIONS =========================
  static Future<List<dynamic>> getQuestionsByTheme(int themeId) async {
    await _setToken();
    final resp = await _dio.get('/questions', queryParameters: {'theme_id': themeId});
    return resp.data is List ? resp.data : (resp.data['data'] ?? []);
  }

  static Future<Response> createQuestion(int themeId, String text, String type) async {
    await _setToken();
    return _dio.post('/questions', data: {
      'theme_id': themeId,
      'text': text,
      'type': type,
    });
  }

  static Future<Response> updateQuestion(int id, String text, String type) async {
    await _setToken();
    return _dio.put('/questions/$id', data: {'text': text, 'type': type});
  }

  static Future<Response> deleteQuestion(int id) async {
    await _setToken();
    return _dio.delete('/questions/$id');
  }

  // ========================= ANSWERS =========================
  static Future<List<dynamic>> getAnswersByQuestion(int questionId) async {
    await _setToken();
    final resp = await _dio.get('/answers', queryParameters: {'question_id': questionId});
    return resp.data is List ? resp.data : (resp.data['data'] ?? []);
  }

  static Future<Response> createAnswer(int questionId, String text, bool isCorrect) async {
    await _setToken();
    return _dio.post('/answers', data: {
      'question_id': questionId,
      'text': text,
      'is_correct': isCorrect
    });
  }

  static Future<Response> updateAnswer(int id, String text, bool isCorrect) async {
    await _setToken();
    return _dio.put('/answers/$id', data: {'text': text, 'is_correct': isCorrect});
  }

  static Future<Response> deleteAnswer(int id) async {
    await _setToken();
    return _dio.delete('/answers/$id');
  }
}
