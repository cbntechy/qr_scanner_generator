import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../models/history_item.dart';
import '../providers/app_provider.dart';

/// Scanner tab — live camera preview that detects QR / barcodes.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  late final MobileScannerController _controller;
  String? _lastScanned;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;

    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null || barcode.rawValue == null) return;

    final value = barcode.rawValue!;
    if (value == _lastScanned) return; // debounce duplicate reads

    _isProcessing = true;
    _lastScanned = value;

    // Save to history
    ref.read(historyProvider.notifier).add(
          HistoryItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            data: value,
            type: HistoryType.scan,
            timestamp: DateTime.now(),
          ),
        );

    // Show result bottom sheet
    _showResultSheet(value);

    // Allow next scan after a short delay
    Future.delayed(const Duration(seconds: 2), () {
      _isProcessing = false;
    });
  }

  void _showResultSheet(String data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Title
            Row(
              children: [
                Icon(Icons.qr_code_scanner,
                    color: Theme.of(ctx).colorScheme.primary),
                const SizedBox(width: 12),
                Text(
                  'Scan Result',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Scanned data
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(ctx)
                    .colorScheme
                    .surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(
                data,
                style: Theme.of(ctx).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 20),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: data));
                      Fluttertoast.showToast(msg: 'Copied to clipboard');
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _lastScanned = null; // allow re-scan
                    },
                    icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                    label: const Text('Scan Again'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      children: [
        // ── Camera preview ──────────────────────────────────────────────
        MobileScanner(
          controller: _controller,
          onDetect: _onDetect,
        ),

        // ── Viewfinder overlay ──────────────────────────────────────────
        Center(
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.7),
                width: 3,
              ),
            ),
          ),
        ),

        // ── Instruction chip ────────────────────────────────────────────
        Positioned(
          bottom: 64,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: colorScheme.surface.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                'Point your camera at a QR code',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                    ),
              ),
            ),
          ),
        ),

        // ── Flash / flip controls ───────────────────────────────────────
        Positioned(
          top: 16,
          right: 16,
          child: Column(
            children: [
              IconButton.filledTonal(
                onPressed: () => _controller.toggleTorch(),
                icon: const Icon(Icons.flash_on_rounded),
                tooltip: 'Toggle flash',
              ),
              const SizedBox(height: 8),
              IconButton.filledTonal(
                onPressed: () => _controller.switchCamera(),
                icon: const Icon(Icons.cameraswitch_rounded),
                tooltip: 'Switch camera',
              ),
            ],
          ),
        ),

        // ── AdMob banner placeholder ────────────────────────────────────
        // TODO: Uncomment when AdMob is ready
        // Positioned(
        //   bottom: 0,
        //   left: 0,
        //   right: 0,
        //   child: AdBannerWidget(),
        // ),
      ],
    );
  }
}
