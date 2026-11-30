import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000'; // Using 127.0.0.1 forces IPv4 to match uvicorn
    }
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return 'http://10.0.2.2:8000';
      }
    } catch (_) {}
    return 'http://127.0.0.1:8000';
  }

  Future<String?> _getToken() async {
    return await FirebaseAuth.instance.currentUser?.getIdToken();
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> getAiInsights() async {
    try {
      final headers = await _getHeaders();
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("No user logged in");
      
      final response = await http.get(
        Uri.parse('$baseUrl/insights/${user.uid}'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint('Failed to load insights: ${response.body}');
        return {
          'savings_tip': 'Unable to generate savings insights right now.',
          'investment_tip': 'Unable to generate investment insights right now.',
          'goal_alert': 'Check your budgets manually.',
        };
      }
    } catch (e) {
      debugPrint('Error fetching AI insights: $e');
      return {
        'savings_tip': 'Make sure your backend is running.',
        'investment_tip': 'Make sure your backend is running.',
        'goal_alert': 'Make sure your backend is running.',
      };
    }
  }

  Future<String> predictRiskProfile(Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/predict_risk'),
        headers: headers,
        body: json.encode(data),
      );

      if (response.statusCode == 200) {
        final resData = json.decode(response.body);
        return resData['risk_profile'] ?? 'Moderate';
      } else {
        debugPrint('Failed to predict risk: ${response.body}');
        return 'Moderate'; // Fallback
      }
    } catch (e) {
      debugPrint('Error predicting risk profile: $e');
      return 'Moderate'; // Fallback
    }
  }

  Future<Map<String, dynamic>> predictSpending() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/predict_spending'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint('Failed to predict spending: ${response.body}');
        return {};
      }
    } catch (e) {
      debugPrint('Error predicting spending: $e');
      return {};
    }
  }

  Future<Map<String, dynamic>> getNews() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/news'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'news': data['news'] ?? []};
      } else {
        return {'success': false, 'error': "Failed to load news (Error: ${response.statusCode})"};
      }
    } catch (e) {
      debugPrint('Error fetching news: $e');
      return {'success': false, 'error': "Network error while fetching news."};
    }
  }

  Future<Map<String, dynamic>> getMarketOverview() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/markets/overview'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {'success': false, 'error': "Failed to load overview"};
      }
    } catch (e) {
      debugPrint('Error fetching market overview: $e');
      return {'success': false, 'error': "Network error."};
    }
  }

  Future<Map<String, dynamic>> getMarketCalendar() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/markets/calendar'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {'success': false, 'error': "Failed to load calendar"};
      }
    } catch (e) {
      debugPrint('Error fetching market calendar: $e');
      return {'success': false, 'error': "Network error."};
    }
  }

  Future<String> chatWithAi(String message) async {
    const int maxRetries = 3;
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      try {
        final headers = await _getHeaders();
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          headers['user-id'] = user.uid;
        }
        
        final response = await http.post(
          Uri.parse('$baseUrl/chat'),
          headers: headers,
          body: json.encode({'message': message}),
        ).timeout(const Duration(seconds: 60));

        if (response.statusCode == 200) {
          final resData = json.decode(response.body);
          return resData['response'] ?? 'FinBrain AI is temporarily unavailable, try again.';
        } else if (response.statusCode == 429 || response.statusCode >= 500) {
          // Rate limit or server error, trigger retry if attempts remain
          if (attempt == maxRetries - 1) {
            debugPrint('API Error: ${response.statusCode} - ${response.body}');
            return 'FinBrain AI Error (${response.statusCode}): ${response.body}';
          }
        } else {
          // Client error (400, 401, 403, 404), no point retrying
          debugPrint('API Error: ${response.statusCode} - ${response.body}');
          return 'FinBrain AI Error (${response.statusCode}): ${response.body}';
        }
      } catch (e) {
        debugPrint('Network/Timeout Error (Attempt $attempt): $e');
      }
      await Future.delayed(Duration(seconds: 1 * (attempt + 1))); // Exponential backoff
    }
    return 'Failed to connect to FinBrain AI after multiple attempts.';
  }

  Stream<String> chatWithAiStream(String message) async* {
    final headers = await _getHeaders();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      headers['user-id'] = user.uid;
    }
    
    final request = http.Request('POST', Uri.parse('$baseUrl/chat'));
    request.headers.addAll(headers);
    request.headers['Content-Type'] = 'application/json';
    request.body = json.encode({'message': message});
    
    try {
      final response = await http.Client().send(request);
      if (response.statusCode != 200) {
        yield 'FinBrain AI Error (${response.statusCode})';
        return;
      }
      
      final stream = response.stream.transform(utf8.decoder);
      await for (var chunk in stream) {
        yield chunk;
      }
    } catch (e) {
      debugPrint('Stream error: $e');
      yield '\n[Connection Error]';
    }
  }

  Future<Map<String, dynamic>> getAiNewsAnalysis() async {
    try {
      final headers = await _getHeaders();
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("No user logged in");
      
      final response = await http.get(
        Uri.parse('$baseUrl/news/${user.uid}/analysis'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        debugPrint('Failed to load news analysis: ${response.body}');
        return {
          'ai_take': 'Unable to generate analysis right now.',
          'news': []
        };
      }
    } catch (e) {
      debugPrint('Error fetching AI news analysis: $e');
      return {
        'ai_take': 'Make sure your backend is running.',
        'news': []
      };
    }
  }

  Future<Map<String, dynamic>> getMutualFunds() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/mutual-funds'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {'success': false, 'error': 'Server error: ${response.statusCode}'};
      }
    } catch (e) {
      debugPrint('Error fetching mutual funds: $e');
      return {'success': false, 'error': e.toString()};
    }
  }
}
