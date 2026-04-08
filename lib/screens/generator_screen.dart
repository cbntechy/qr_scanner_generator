import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:share_plus/share_plus.dart' show Share;

import '../models/history_item.dart';
import '../providers/app_provider.dart';

/// Generator tab — enter text / URL and render a beautiful QR code.
class GeneratorScreen extends ConsumerStatefulWidget {
  const GeneratorScreen({super.key});

  @override
  ConsumerState<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends ConsumerState<GeneratorScreen> {
  final _textController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Generate the QR code from the current input text.
  void _generate() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter some text or a URL');
      return;
    }

    // Update providers
    ref.read(qrInputProvider.notifier).state = text;
    ref.read(generatedQrDataProvider.notifier).state = text;

    // Save to history
    ref.read(historyProvider.notifier).add(
          HistoryItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            data: text,
            type: HistoryType.generation,
            timestamp: DateTime.now(),
          ),
        );

    // Dismiss keyboard
    _focusNode.unfocus();

    Fluttertoast.showToast(msg: 'QR code generated!');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final qrData = ref.watch(generatedQrDataProvider);

    return GestureDetector(
      onTap: () => _focusNode.unfocus(), // dismiss keyboard on tap outside
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        children: [
          // ── Section header ──────────────────────────────────────────────
          Text(
            'Create QR Code',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Enter text, a URL, or any data below.',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),

          // ── Input field ─────────────────────────────────────────────────
          TextField(
            controller: _textController,
            focusNode: _focusNode,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: 'e.g. https://example.com',
              filled: true,
              fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: colorScheme.primary,
                  width: 2,
                ),
              ),
              prefixIcon:
                  const Icon(Icons.text_fields_rounded, size: 22),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear_rounded),
                onPressed: () {
                  _textController.clear();
                  ref.read(generatedQrDataProvider.notifier).state = null;
                },
              ),
            ),
            onSubmitted: (_) => _generate(),
          ),
          const SizedBox(height: 16),

          // ── Generate button ─────────────────────────────────────────────
          FilledButton.icon(
            onPressed: _generate,
            icon: const Icon(Icons.qr_code_2_rounded),
            label: const Text('Generate QR Code'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 32),

          // ── QR preview ──────────────────────────────────────────────────
          if (qrData != null && qrData.isNotEmpty) ...[
            Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.shadow.withValues(alpha: 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: PrettyQrView.data(
                    data: qrData,
                    errorCorrectLevel: QrErrorCorrectLevel.M,
                    decoration: const PrettyQrDecoration(
                      shape: PrettyQrSmoothSymbol(
                        color: Color(0xFF1A1A2E),
                      ),
                      // TODO: Add embedded logo once assets are set up
                      // image: PrettyQrDecorationImage(
                      //   image: AssetImage('assets/icons/app_icon.png'),
                      //   position: PrettyQrDecorationImagePosition.embedded,
                      // ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── QR action buttons ───────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ActionChip(
                  icon: Icons.copy_rounded,
                  label: 'Copy',
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: qrData));
                    Fluttertoast.showToast(msg: 'Copied to clipboard');
                  },
                ),
                const SizedBox(width: 12),
                _ActionChip(
                  icon: Icons.share_rounded,
                  label: 'Share',
                  onTap: () {
                    Share.share(qrData);
                  },
                ),
                const SizedBox(width: 12),
                _ActionChip(
                  icon: Icons.save_alt_rounded,
                  label: 'Save',
                  onTap: () {
                    // TODO: Implement save to gallery using
                    // image_gallery_saver_plus + screenshot / render
                    Fluttertoast.showToast(msg: 'Save coming soon!');
                  },
                ),
              ],
            ),
          ] else ...[
            // Empty-state illustration
            SizedBox(
              height: 260,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.qr_code_2_rounded,
                      size: 80,
                      color: colorScheme.onSurface.withValues(alpha: 0.15),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Your QR code will appear here',
                      style: textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          // ── AdMob banner placeholder ────────────────────────────────────
          // TODO: Uncomment when AdMob is ready
          // const SizedBox(height: 16),
          // AdBannerWidget(),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Small reusable action chip widget
// ─────────────────────────────────────────────────────────────────────────────

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.secondaryContainer,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: colorScheme.onSecondaryContainer),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
