import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/models/food_item.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers/food_scanner_provider.dart';
import '../food_detail/food_detail_screen.dart';

class LiveScanScreen extends ConsumerStatefulWidget {
  const LiveScanScreen({super.key});

  @override
  ConsumerState<LiveScanScreen> createState() => _LiveScanScreenState();
}

class _LiveScanScreenState extends ConsumerState<LiveScanScreen> {
  CameraController? _cameraController;
  bool _cameraReady = false;
  bool _cameraError = false;
  Timer? _liveScanTimer;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final isMobile = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (!isMobile && !kIsWeb) {
      if (mounted) setState(() => _cameraError = true);
      return;
    }
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _cameraError = true);
        return;
      }
      final controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _cameraReady = true;
      });
    } catch (_) {
      if (mounted) setState(() => _cameraError = true);
    }
  }

  String _mimeFromName(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  Future<void> _analyzeXFile(XFile file) async {
    final bytes = await file.readAsBytes();
    final mime = file.mimeType ?? _mimeFromName(file.name);
    await ref
        .read(foodScannerProvider.notifier)
        .analyzeImageBytes(bytes, mimeType: mime);
  }

  void _toggleLiveScan() {
    final notifier = ref.read(foodScannerProvider.notifier);
    final isLive = ref.read(foodScannerProvider).isLiveScanning;

    if (isLive) {
      _liveScanTimer?.cancel();
      notifier.setLiveScanning(false);
    } else {
      notifier.setLiveScanning(true);
      _captureAndAnalyze();
      _liveScanTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => _captureAndAnalyze(),
      );
    }
  }

  Future<void> _captureSinglePhoto() async {
    _liveScanTimer?.cancel();
    ref.read(foodScannerProvider.notifier).setLiveScanning(false);

    if (_cameraReady && _cameraController != null) {
      try {
        final file = await _cameraController!.takePicture();
        await _analyzeXFile(file);
        return;
      } catch (_) {}
    }

    // Fallback to system camera picker on devices where inline CameraController isn't active.
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1280,
      );
      if (picked != null) {
        await _analyzeXFile(picked);
      }
    } catch (_) {
      await ref.read(foodScannerProvider.notifier).runDemoLiveScan();
    }
  }

  Future<void> _captureAndAnalyze() async {
    final state = ref.read(foodScannerProvider);
    if (state.isAnalyzing) return;

    if (_cameraReady && _cameraController != null) {
      try {
        final file = await _cameraController!.takePicture();
        await _analyzeXFile(file);
        return;
      } catch (_) {
        // Fallback to demo scan if camera capture fails on emulator.
      }
    }
    await ref.read(foodScannerProvider.notifier).runDemoLiveScan();
  }

  Future<void> _pickFromGallery() async {
    _liveScanTimer?.cancel();
    ref.read(foodScannerProvider.notifier).setLiveScanning(false);
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1280,
      );
      if (picked != null) {
        await _analyzeXFile(picked);
      }
    } catch (_) {
      await ref.read(foodScannerProvider.notifier).runDemoLiveScan();
    }
  }

  void _openFoodDetail(DetectedFood detected) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FoodDetailScreen(
          food: detected.food,
          confidence: detected.confidence,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _liveScanTimer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final scanState = ref.watch(foodScannerProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.liveScanTitle),
        actions: [
          if (scanState.detectedFoods.isNotEmpty)
            IconButton(
              tooltip: l10n.delete,
              onPressed: () {
                _liveScanTimer?.cancel();
                ref.read(foodScannerProvider.notifier).clearDetections();
              },
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;
          final viewport = _buildCameraViewport(context, l10n, lang, scanState, scheme);
          final resultsPanel = _buildResultsPanel(context, l10n, lang, scanState, scheme);

          if (isWide) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(flex: 6, child: viewport),
                  const SizedBox(width: 16),
                  Expanded(flex: 5, child: resultsPanel),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: viewport,
                ),
              ),
              Expanded(
                flex: 5,
                child: resultsPanel,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCameraViewport(
    BuildContext context,
    AppLocalizations l10n,
    String lang,
    FoodScannerState scanState,
    ColorScheme scheme,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        color: Colors.black,
        child: LayoutBuilder(
          builder: (context, box) {
            return Stack(
              fit: StackFit.expand,
              children: [
                if (scanState.lastCapturedImageBytes != null)
                  Image.memory(
                    scanState.lastCapturedImageBytes!,
                    fit: BoxFit.cover,
                  )
                else if (_cameraReady && _cameraController != null)
                  CameraPreview(_cameraController!)
                else
                  _buildFallbackCanvas(context, l10n, scheme),

                // Live bounding boxes pointing to each detected food & its calories
                ...scanState.detectedFoods.map((detected) {
                  final rect = detected.boundingBox;
                  final left = rect.left * box.maxWidth;
                  final top = rect.top * box.maxHeight;
                  final width = rect.width * box.maxWidth;
                  final height = rect.height * box.maxHeight;

                  return Positioned(
                    left: left,
                    top: top,
                    width: width.clamp(120.0, box.maxWidth - left),
                    height: height.clamp(72.0, box.maxHeight - top),
                    child: GestureDetector(
                      onTap: () => _openFoodDetail(detected),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: const Color(0xFF34D399),
                            width: 2.5,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          color: const Color(0xFF10B981).withValues(alpha: 0.14),
                        ),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: const BoxDecoration(
                              color: Color(0xDD065F46),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(11),
                                bottomRight: Radius.circular(11),
                              ),
                            ),
                            child: Text(
                              '${detected.food.emoji} ${detected.food.localizedName(lang)}\n${detected.food.calories.round()} kcal • ${(detected.confidence * 100).round()}%',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),

                // Live badge
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: scanState.isLiveScanning
                          ? Colors.redAccent
                          : Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          scanState.isLiveScanning
                              ? Icons.fiber_manual_record
                              : Icons.center_focus_strong,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          scanState.isLiveScanning ? 'LIVE GEMINI' : 'GEMINI AI',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Analyzing overlay
                if (scanState.isAnalyzing)
                  Container(
                    color: Colors.black45,
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: Colors.white),
                        const SizedBox(height: 12),
                        Text(
                          l10n.analyzingFrame,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Bottom action bar
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed:
                            scanState.isAnalyzing ? null : _captureSinglePhoto,
                        icon: const Icon(Icons.camera_alt),
                        label: Text(l10n.capturePhoto),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _toggleLiveScan,
                        icon: Icon(
                          scanState.isLiveScanning
                              ? Icons.pause_circle
                              : Icons.videocam,
                        ),
                        label: Text(
                          scanState.isLiveScanning
                              ? l10n.stopLiveScan
                              : l10n.startLiveScan,
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed:
                            scanState.isAnalyzing ? null : _pickFromGallery,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(l10n.pickFromGallery),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFallbackCanvas(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
  ) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _cameraError ? Icons.videocam_off_outlined : Icons.camera_alt_outlined,
            size: 44,
            color: Colors.white70,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.cameraUnavailable,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white54),
            ),
            onPressed: () =>
                ref.read(foodScannerProvider.notifier).runDemoLiveScan(),
            icon: const Icon(Icons.auto_awesome),
            label: Text(l10n.runDemoScan),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsPanel(
    BuildContext context,
    AppLocalizations l10n,
    String lang,
    FoodScannerState scanState,
    ColorScheme scheme,
  ) {
    if (scanState.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_rounded, color: scheme.error, size: 36),
              const SizedBox(height: 8),
              Text(
                '${l10n.errorGeneric}\n${scanState.errorMessage}',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.error),
              ),
              if (scanState.lastCapturedImageBytes != null) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => ref
                      .read(foodScannerProvider.notifier)
                      .analyzeImageBytes(
                        scanState.lastCapturedImageBytes!,
                        mimeType: scanState.lastMimeType,
                      ),
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retry),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final foods = scanState.detectedFoods;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.detectedFoods(foods.length),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              if (foods.isNotEmpty)
                Chip(
                  label: Text(
                    'Total: ${scanState.totalDetectedCalories.round()} kcal',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          Text(
            l10n.tapFoodForDetails,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: foods.isEmpty
                ? Center(
                    child: FilledButton.tonalIcon(
                      onPressed: () => ref
                          .read(foodScannerProvider.notifier)
                          .runDemoLiveScan(),
                      icon: const Icon(Icons.auto_awesome),
                      label: Text(l10n.runDemoScan),
                    ),
                  )
                : ListView.separated(
                    itemCount: foods.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final detected = foods[index];
                      final food = detected.food;
                      return Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          onTap: () => _openFoodDetail(detected),
                          leading: CircleAvatar(
                            backgroundColor: scheme.primaryContainer,
                            child: Text(
                              food.emoji,
                              style: const TextStyle(fontSize: 22),
                            ),
                          ),
                          title: Text(
                            food.localizedName(lang),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${food.calories.round()} kcal • C:${food.carbs.round()}g P:${food.protein.round()}g F:${food.fat.round()}g',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
