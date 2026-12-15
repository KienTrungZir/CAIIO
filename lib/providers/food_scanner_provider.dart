import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/food_item.dart';
import '../data/services/food_ai_service.dart';

final foodAiServiceProvider = Provider<FoodAiService>((ref) {
  final service = FoodAiService();
  ref.onDispose(service.dispose);
  return service;
});

class FoodScannerState {
  const FoodScannerState({
    this.isLiveScanning = false,
    this.isAnalyzing = false,
    this.detectedFoods = const [],
    this.lastCapturedImageBytes,
    this.lastMimeType = 'image/jpeg',
    this.errorMessage,
  });

  final bool isLiveScanning;
  final bool isAnalyzing;
  final List<DetectedFood> detectedFoods;
  final Uint8List? lastCapturedImageBytes;
  final String lastMimeType;
  final String? errorMessage;

  double get totalDetectedCalories => detectedFoods.fold<double>(
        0,
        (sum, item) => sum + item.food.calories,
      );

  FoodScannerState copyWith({
    bool? isLiveScanning,
    bool? isAnalyzing,
    List<DetectedFood>? detectedFoods,
    Uint8List? lastCapturedImageBytes,
    String? lastMimeType,
    bool clearImage = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FoodScannerState(
      isLiveScanning: isLiveScanning ?? this.isLiveScanning,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      detectedFoods: detectedFoods ?? this.detectedFoods,
      lastCapturedImageBytes: clearImage
          ? null
          : (lastCapturedImageBytes ?? this.lastCapturedImageBytes),
      lastMimeType: lastMimeType ?? this.lastMimeType,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class FoodScannerNotifier extends StateNotifier<FoodScannerState> {
  FoodScannerNotifier(this._aiService) : super(const FoodScannerState());

  final FoodAiService _aiService;

  void setLiveScanning(bool active) {
    state = state.copyWith(isLiveScanning: active, clearError: true);
  }

  /// Cross-platform (Web, Android, iOS, Desktop): sends image bytes + prompt to Gemini API.
  Future<void> analyzeImageBytes(
    Uint8List bytes, {
    String mimeType = 'image/jpeg',
  }) async {
    state = state.copyWith(
      isAnalyzing: true,
      lastCapturedImageBytes: bytes,
      lastMimeType: mimeType,
      clearError: true,
    );
    try {
      final detections = await _aiService.analyzeImageBytes(
        bytes,
        mimeType: mimeType,
      );
      state = state.copyWith(
        isAnalyzing: false,
        detectedFoods: detections,
      );
    } catch (e) {
      state = state.copyWith(
        isAnalyzing: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> runDemoLiveScan() async {
    state = state.copyWith(
      isAnalyzing: true,
      isLiveScanning: true,
      clearImage: true,
      clearError: true,
    );
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final detections = FoodAiService.generateDemoDetections();
    state = state.copyWith(
      isAnalyzing: false,
      detectedFoods: detections,
    );
  }

  void clearDetections() {
    state = const FoodScannerState();
  }
}

final foodScannerProvider =
    StateNotifierProvider<FoodScannerNotifier, FoodScannerState>((ref) {
  return FoodScannerNotifier(ref.watch(foodAiServiceProvider));
});
