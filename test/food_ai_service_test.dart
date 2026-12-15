import 'dart:convert';

import 'package:aicv_pj/data/services/food_ai_service.dart';
import 'package:aicv_pj/data/services/gemini_food_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FoodAiService', () {
    test('maps raw ML Kit labels to matching CAIIO foods with bounding boxes', () {
      final detected = FoodAiService.mapLabelsToDetectedFoods([
        ('Noodle soup', 0.91),
        ('Iced coffee', 0.82),
      ]);

      expect(detected.length, 2);
      expect(detected.first.food.id, 'pho_bo');
      expect(detected.last.food.id, 'ca_phe_sua_da');
      expect(detected.first.boundingBox.width, greaterThan(0));
    });

    test('generates multi-food demo detections with valid confidence', () {
      final detections = FoodAiService.generateDemoDetections(seed: 42);
      expect(detections, isNotEmpty);
      for (final item in detections) {
        expect(item.confidence, inInclusiveRange(0.5, 1.0));
        expect(item.food.calories, greaterThan(0));
      }
    });
  });

  group('GeminiFoodService', () {
    test('parses Gemini Vision JSON output with box_2d and nutrition info', () {
      final innerJson = jsonEncode({
        'foods': [
          {
            'name_vi': 'Bún bò Huế',
            'name_en': 'Hue Beef Noodle Soup',
            'emoji': '🍜',
            'serving_vi': '1 tô lớn (600g)',
            'serving_en': '1 large bowl (600g)',
            'serving_grams': 600,
            'calories': 510,
            'carbs': 58,
            'protein': 31,
            'fat': 16,
            'fiber': 3.5,
            'sugar': 5.0,
            'category': 'vietnamese',
            'ingredients_vi': ['Bún sợi to', 'Thịt bò', 'Chả cua'],
            'ingredients_en': ['Thick rice noodles', 'Beef', 'Crab cake'],
            'tip_vi': 'Giàu protein, nên ăn kèm nhiều rau sống.',
            'tip_en': 'High protein; pair with fresh herbs.',
            'confidence': 0.94,
            'box_2d': [100, 200, 700, 800],
          }
        ]
      });

      final fakeApiResponse = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': '```json\n$innerJson\n```'}
              ]
            }
          }
        ]
      });

      final detections = GeminiFoodService.parseGeminiResponse(fakeApiResponse);
      expect(detections.length, 1);

      final first = detections.first;
      expect(first.food.nameVi, 'Bún bò Huế');
      expect(first.food.calories, 510);
      expect(first.confidence, 0.94);
      expect(first.boundingBox.left, closeTo(0.2, 0.001));
      expect(first.boundingBox.top, closeTo(0.1, 0.001));
      expect(first.boundingBox.right, closeTo(0.8, 0.001));
      expect(first.boundingBox.bottom, closeTo(0.7, 0.001));
    });
  });
}
