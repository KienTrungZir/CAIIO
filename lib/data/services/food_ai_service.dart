import 'dart:math';
import 'dart:ui';

import '../models/food_item.dart';
import '../repositories/food_catalog.dart';
import 'gemini_food_service.dart';

/// Primary food recognition service for CAIIO.
/// Sends captured/picked images + prompt directly to Gemini Vision API
/// and returns structured multi-food detections with 2D bounding boxes and nutrition.
class FoodAiService {
  FoodAiService({GeminiFoodService? geminiService})
      : _geminiService = geminiService ?? GeminiFoodService();

  final GeminiFoodService _geminiService;

  /// Sends raw image bytes with the nutrition prompt to Gemini API.
  Future<List<DetectedFood>> analyzeImageBytes(
    List<int> bytes, {
    String mimeType = 'image/jpeg',
  }) {
    return _geminiService.analyzeImageBytes(bytes, mimeType: mimeType);
  }

  /// Maps offline labels into structured [DetectedFood] objects (utility/fallback).
  static List<DetectedFood> mapLabelsToDetectedFoods(
    List<(String label, double confidence)> rawLabels,
  ) {
    final matched = <String, DetectedFood>{};
    final defaultBoxes = <Rect>[
      const Rect.fromLTWH(0.08, 0.16, 0.44, 0.34),
      const Rect.fromLTWH(0.54, 0.24, 0.38, 0.32),
      const Rect.fromLTWH(0.22, 0.56, 0.52, 0.28),
    ];

    for (final (rawLabel, confidence) in rawLabels) {
      final lower = rawLabel.toLowerCase();
      for (final food in FoodCatalog.items) {
        if (matched.containsKey(food.id)) continue;
        final isHit = food.keywords.any(
          (kw) => lower.contains(kw) || kw.contains(lower),
        );
        if (isHit) {
          final idx = matched.length % defaultBoxes.length;
          matched[food.id] = DetectedFood(
            food: food,
            confidence: confidence.clamp(0.5, 0.99),
            boundingBox: defaultBoxes[idx],
          );
          break;
        }
      }
      if (matched.length >= 3) break;
    }

    return matched.values.toList();
  }

  /// Offline demo multi-food tray generator for emulator testing when no camera/photo is available.
  static List<DetectedFood> generateDemoDetections({int? seed}) {
    final rng = Random(seed ?? DateTime.now().millisecondsSinceEpoch);
    final trays = <List<String>>[
      ['pho_bo', 'goi_cuon', 'ca_phe_sua_da'],
      ['com_tam', 'tra_sua'],
      ['banh_mi', 'trung_op_la', 'ca_phe_sua_da'],
      ['salad_uc_ga', 'ca_hoi_ap_chao'],
    ];
    final chosenIds = trays[rng.nextInt(trays.length)];
    final boxes = <Rect>[
      const Rect.fromLTWH(0.08, 0.15, 0.46, 0.34),
      const Rect.fromLTWH(0.52, 0.30, 0.40, 0.30),
      const Rect.fromLTWH(0.16, 0.55, 0.46, 0.26),
    ];

    final results = <DetectedFood>[];
    for (var i = 0; i < chosenIds.length; i++) {
      final item = FoodCatalog.findById(chosenIds[i]);
      if (item != null) {
        results.add(
          DetectedFood(
            food: item,
            confidence: 0.84 + rng.nextDouble() * 0.13,
            boundingBox: boxes[i % boxes.length],
          ),
        );
      }
    }
    return results;
  }

  Future<void> dispose() async {
    _geminiService.dispose();
  }
}
