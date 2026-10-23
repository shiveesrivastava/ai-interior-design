import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/generate_response.dart';
import '../widgets/app_ui.dart';
import '../widgets/buttons.dart';
import '../widgets/image_card.dart';
import 'ar_placement_screen.dart';
import 'ar_screen.dart';
import 'home_screen.dart';

class ResultScreen extends StatelessWidget {
  final File originalImage;
  final GenerateResponse response;
  const ResultScreen({super.key, required this.originalImage, required this.response});

  void _openPreview(BuildContext context, {File? localFile, Uint8List? memoryBytes, String? networkUrl, required String title}) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => _ImagePreviewScreen(localFile: localFile, memoryBytes: memoryBytes, networkUrl: networkUrl, title: title)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your new room'),
        automaticallyImplyLeading: false,
        actions: [TextButton(onPressed: () => Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const HomeScreen()), (route) => false), child: const Text('Start Over'))],
      ),
      body: RoomAiBackground(
        withGlow: false,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Eyebrow('Design complete'),
              const SizedBox(height: 7),
              const Text('A new point of view.', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),
              if (response.cacheHit) Padding(padding: const EdgeInsets.only(bottom: 12), child: Chip(avatar: Icon(Icons.bolt_rounded, size: 16, color: scheme.primary), label: const Text('Served from cache'))),
              response.hasImage
                  ? FrostedCard(
                      padding: const EdgeInsets.all(8),
                      child: GestureDetector(
                        onTap: () => _openPreview(context, memoryBytes: response.imageBytes, networkUrl: response.outputUrl, title: 'AI generated room'),
                        child: Stack(
                          children: [
                            ImageCard(memoryBytes: response.imageBytes, networkUrl: response.outputUrl, height: 330, borderRadius: 18),
                            const Positioned(right: 12, bottom: 12, child: _PreviewHint()),
                          ],
                        ),
                      ),
                    )
                  : FrostedCard(child: SizedBox(height: 260, child: Center(child: Text('No image returned from server.', style: TextStyle(color: scheme.error))))),
              const SizedBox(height: 16),
              Row(children: [Expanded(child: _MetaCard(icon: Icons.auto_awesome_rounded, label: 'AI generated')), const SizedBox(width: 10), Expanded(child: _MetaCard(icon: Icons.timer_outlined, label: '${(response.processingTimeMs / 1000).toStringAsFixed(1)}s'))]),
              const SizedBox(height: 20),
              const Text('Before & after', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              FrostedCard(
                padding: const EdgeInsets.all(8),
                child: GestureDetector(
                  onTap: () => _openPreview(context, localFile: originalImage, title: 'Original room'),
                  child: Stack(
                    children: [
                      ImageCard(localFile: originalImage, height: 190, borderRadius: 18),
                      const Positioned(right: 12, bottom: 12, child: _PreviewHint()),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              if (response.hasImage)
                PrimaryButton(
                  label: 'View in AR',
                  icon: Icons.view_in_ar_rounded,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ArPlacementScreen(
                        imageBytes: response.imageBytes,
                        generatedImageUrl: response.outputUrl,
                      ),
                    ),
                  ),
                ),
              if (response.hasImage) ...[
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ArScreen(
                          imageBytes: response.imageBytes,
                          generatedImageUrl: response.outputUrl,
                        ),
                      ),
                    ),
                    label: const Text('Use simple camera overlay instead'),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              OutlinedButton.icon(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.tune_rounded), label: const Text('Try a Different Style')),
            ]),
          ),
        ),
      ),
    );
  }
}

class _PreviewHint extends StatelessWidget {
  const _PreviewHint();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: .68), borderRadius: BorderRadius.circular(12)),
      child: const Padding(padding: EdgeInsets.symmetric(horizontal: 10, vertical: 7), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.zoom_in_rounded, size: 16, color: Colors.white), SizedBox(width: 5), Text('Open', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))])),
    );
  }
}

class _ImagePreviewScreen extends StatelessWidget {
  final File? localFile;
  final Uint8List? memoryBytes;
  final String? networkUrl;
  final String title;

  const _ImagePreviewScreen({this.localFile, this.memoryBytes, this.networkUrl, required this.title});

  Widget _image() {
    if (localFile != null) return Image.file(localFile!, fit: BoxFit.contain);
    if (memoryBytes != null) return Image.memory(memoryBytes!, fit: BoxFit.contain);
    return CachedNetworkImage(imageUrl: networkUrl!, fit: BoxFit.contain, placeholder: (_, __) => const CircularProgressIndicator(color: Colors.white), errorWidget: (_, __, ___) => const Icon(Icons.broken_image_outlined, color: Colors.white, size: 54));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(title), backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: Center(child: InteractiveViewer(minScale: 1, maxScale: 5, panEnabled: true, child: _image())),
    );
  }
}

class _MetaCard extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaCard({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => FrostedCard(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12), borderRadius: BorderRadius.circular(17), child: Row(children: [Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 8), Flexible(child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)))]));
}