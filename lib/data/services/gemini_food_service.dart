import 'dart:convert';
import 'dart:ui';

import 'package:http/http.dart' as http;

import '../../core/config/gemini_config.dart';
import '../models/food_item.dart';

class GeminiApiException implements Exception {
  const GeminiApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => statusCode != null
      ? 'Gemini API ($statusCode): $message'
      : 'Gemini API: $message';
}

class GeminiFoodService {
  GeminiFoodService({
    http.Client? client,
    String? apiKey,
    String? model,
  })  : _client = client ?? http.Client(),
        _apiKey = apiKey ?? GeminiConfig.apiKey,
        _model = model ?? GeminiConfig.model;

  final http.Client _client;
  final String _apiKey;
  final String _model;

  static const String foodAnalysisPrompt = '''
You are CAIIO, an expert Vietnamese and international nutritionist AI.
Analyze the provided food image carefully and identify EVERY visible food dish or drink item.

Return ONLY valid JSON matching this exact schema (no markdown, no extra text):
{
  "foods": [
    {
      "name_vi": "Tên món ăn bằng tiếng Việt",
      "name_en": "Food name in English",
      "emoji": "🍜",
      "serving_vi": "1 phần ước lượng (vd: 1 tô vừa 500g)",
      "serving_en": "Estimated serving (e.g. 1 medium bowl 500g)",
      "serving_grams": 500,
      "calories": 430,
      "carbs": 54,
      "protein": 28,
      "fat": 11,
      "fiber": 3.0,
      "sugar": 4.5,
      "category": "vietnamese | healthy | fastFood | drinks",
      "ingredients_vi": ["Thành phần 1", "Thành phần 2"],
      "ingredients_en": ["Ingredient 1", "Ingredient 2"],
      "tip_vi": "Lời khuyên dinh dưỡng ngắn gọn bằng tiếng Việt",
      "tip_en": "Concise nutrition tip in English",
      "confidence": 0.92,
      "box_2d": [150, 100, 650, 550]
    }
  ]
}

Rules:
- "box_2d" MUST be [ymin, xmin, ymax, xmax] normalized to integers 0..1000 pointing to the exact region of that food item in the image.
- Estimate realistic calories and macros for the visible portion size.
- If no food or drink is visible in the image, return {"foods": []}.
''';

  Future<List<DetectedFood>> analyzeImageBytes(
    List<int> imageBytes, {
    String mimeType = 'image/jpeg',
  }) async {
    if (_apiKey.trim().isEmpty) {
      throw const GeminiApiException('Thiếu Gemini API Key.');
    }

    final payload = <String, dynamic>{
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': foodAnalysisPrompt},
            {
              'inlineData': {
                'mimeType': mimeType,
                'data': base64Encode(imageBytes),
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.2,
        'responseMimeType': 'application/json',
      },
    };

    final endpoints = _buildEndpoints();
    GeminiApiException? lastError;

    for (final uri in endpoints) {
      try {
        final response = await _client
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(payload),
            )
            .timeout(const Duration(seconds: 30));

        if (response.statusCode >= 200 && response.statusCode < 300) {
          return parseGeminiResponse(response.body);
        }

        lastError = GeminiApiException(
          _extractErrorMessage(response.body),
          statusCode: response.statusCode,
        );
      } catch (e) {
        if (e is GeminiApiException) {
          lastError = e;
        } else {
          lastError = GeminiApiException(e.toString());
        }
      }
    }

    throw lastError ?? const GeminiApiException('Không thể kết nối Gemini API.');
  }

  List<Uri> _buildEndpoints() {
    final encodedKey = Uri.encodeQueryComponent(_apiKey);
    final vertexUri = Uri.parse(
      'https://aiplatform.googleapis.com/v1/publishers/google/models/$_model:generateContent?key=$encodedKey',
    );
    final aiStudioUri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$encodedKey',
    );

    // Keys starting with "AQ." are Vertex AI Express Mode keys; try Vertex first.
    if (_apiKey.startsWith('AQ.')) {
      return [vertexUri, aiStudioUri];
    }
    return [aiStudioUri, vertexUri];
  }

  /// Parses the raw HTTP body returned by Gemini `generateContent`.
  static List<DetectedFood> parseGeminiResponse(String responseBody) {
    final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      return [];
    }

    final content = candidates.first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    if (parts == null || parts.isEmpty) {
      return [];
    }

    final rawText = parts
        .map((p) => (p as Map<String, dynamic>)['text']?.toString() ?? '')
        .join('\n')
        .trim();

    if (rawText.isEmpty) return [];

    final cleanedJson = _stripMarkdownFences(rawText);
    final parsed = jsonDecode(cleanedJson);

    final List<dynamic> foodList;
    if (parsed is List) {
      foodList = parsed;
    } else if (parsed is Map<String, dynamic> && parsed['foods'] is List) {
      foodList = parsed['foods'] as List<dynamic>;
    } else {
      return [];
    }

    final defaultBoxes = <Rect>[
      const Rect.fromLTWH(0.08, 0.16, 0.44, 0.34),
      const Rect.fromLTWH(0.54, 0.24, 0.38, 0.32),
      const Rect.fromLTWH(0.20, 0.56, 0.52, 0.28),
    ];

    final results = <DetectedFood>[];
    for (var i = 0; i < foodList.length; i++) {
      final item = foodList[i];
      if (item is! Map<String, dynamic>) continue;

      final nameVi = (item['name_vi']?.toString().trim().isNotEmpty ?? false)
          ? item['name_vi'].toString().trim()
          : (item['name_en']?.toString().trim() ?? 'Món ăn');
      final nameEn = (item['name_en']?.toString().trim().isNotEmpty ?? false)
          ? item['name_en'].toString().trim()
          : nameVi;

      final food = FoodItem(
        id: 'gemini_${i}_${nameEn.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}',
        nameVi: nameVi,
        nameEn: nameEn,
        servingLabelVi: item['serving_vi']?.toString() ?? '1 khẩu phần',
        servingLabelEn: item['serving_en']?.toString() ?? '1 serving',
        servingGrams: _toInt(item['serving_grams'], fallback: 250),
        calories: _toDouble(item['calories'], fallback: 250),
        carbs: _toDouble(item['carbs'], fallback: 30),
        protein: _toDouble(item['protein'], fallback: 12),
        fat: _toDouble(item['fat'], fallback: 8),
        fiber: _toDouble(item['fiber'], fallback: 2),
        sugar: _toDouble(item['sugar'], fallback: 4),
        category: _parseCategory(item['category']?.toString()),
        ingredientsVi: _toStringList(item['ingredients_vi']),
        ingredientsEn: _toStringList(item['ingredients_en']),
        tipVi: item['tip_vi']?.toString() ??
            'Cân đối khẩu phần phù hợp với mục tiêu calo hằng ngày của bạn.',
        tipEn: item['tip_en']?.toString() ??
            'Balance your serving size with your daily calorie goal.',
        keywords: [nameEn.toLowerCase(), nameVi.toLowerCase()],
        emoji: (item['emoji']?.toString().trim().isNotEmpty ?? false)
            ? item['emoji'].toString().trim()
            : '🍽️',
      );

      final confidence =
          _toDouble(item['confidence'], fallback: 0.88).clamp(0.1, 1.0);
      final box = _parseBox2d(item['box_2d']) ??
          defaultBoxes[i % defaultBoxes.length];

      results.add(
        DetectedFood(
          food: food,
          confidence: confidence,
          boundingBox: box,
        ),
      );
    }

    return results;
  }

  static Rect? _parseBox2d(dynamic raw) {
    if (raw is! List || raw.length != 4) return null;
    final ymin = (_toDouble(raw[0], fallback: 150) / 1000).clamp(0.0, 0.92);
    final xmin = (_toDouble(raw[1], fallback: 100) / 1000).clamp(0.0, 0.92);
    final ymax = (_toDouble(raw[2], fallback: 600) / 1000).clamp(0.08, 1.0);
    final xmax = (_toDouble(raw[3], fallback: 600) / 1000).clamp(0.08, 1.0);
    if (xmax <= xmin || ymax <= ymin) return null;
    return Rect.fromLTRB(xmin, ymin, xmax, ymax);
  }

  static FoodCategory _parseCategory(String? raw) {
    return switch (raw?.toLowerCase().trim()) {
      'vietnamese' => FoodCategory.vietnamese,
      'healthy' => FoodCategory.healthy,
      'fastfood' || 'fast_food' => FoodCategory.fastFood,
      'drinks' || 'drink' => FoodCategory.drinks,
      _ => FoodCategory.vietnamese,
    };
  }

  static String _stripMarkdownFences(String text) {
    var cleaned = text.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '');
      cleaned = cleaned.replaceFirst(RegExp(r'\s*```$'), '');
    }
    return cleaned.trim();
  }

  static String _extractErrorMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['error'] is Map) {
        return (decoded['error']['message'] ?? body).toString();
      }
    } catch (_) {}
    return body.length > 200 ? '${body.substring(0, 200)}...' : body;
  }

  static double _toDouble(dynamic value, {required double fallback}) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  static int _toInt(dynamic value, {required int fallback}) {
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }
    return const [];
  }

  void dispose() {
    _client.close();
  }
}
