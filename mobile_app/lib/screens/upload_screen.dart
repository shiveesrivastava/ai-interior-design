import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/design_request.dart';
import '../models/interior_style.dart';
import '../widgets/app_ui.dart';
import '../widgets/buttons.dart';
import '../widgets/image_card.dart';
import '../widgets/placement_picker.dart';
import '../widgets/style_chip.dart';
import 'loading_screen.dart';

class UploadScreen extends StatefulWidget {
  final DesignMode initialMode;

  const UploadScreen({super.key, this.initialMode = DesignMode.redesign});
  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  File? _selectedImage;
  late DesignMode _mode;
  InteriorStyle? _selectedStyle;
  Offset? _placement;
  final _descriptionController = TextEditingController();
  final _customStyleController = TextEditingController();
  final _picker = ImagePicker();
  static const int _minLength = 3;
  static const int _maxLength = 500;
  static const int _backendImageSize = 512;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _descriptionController.addListener(() => setState(() {}));
    _customStyleController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _customStyleController.dispose();
    super.dispose();
  }

  bool get _isCustomStyle => _selectedStyle?.isCustom ?? false;
  bool get _customStyleOk => !_isCustomStyle || _customStyleController.text.trim().length >= _minLength;
  bool get _descriptionOk => _descriptionController.text.trim().length >= _minLength;
  bool get _placementOk => _mode != DesignMode.addFurniture || _placement != null;
  bool get _canGenerate => _selectedImage != null && _selectedStyle != null && _customStyleOk && _descriptionOk && _placementOk;

  List<String> get _missingItems {
    final missing = <String>[];
    if (_selectedImage == null) missing.add('a photo');
    if (_selectedStyle == null) {
      missing.add('a style');
    } else if (!_customStyleOk) {
      missing.add('your custom style');
    }
    if (!_descriptionOk) missing.add('a description');
    if (_selectedImage != null && !_placementOk) missing.add('a spot on the photo');
    return missing;
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, maxWidth: 1600, maxHeight: 1600, imageQuality: 90);
      if (picked != null) setState(() { _selectedImage = File(picked.path); _placement = null; });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not access camera/gallery: $e')));
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF18221B),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4))),
            const SizedBox(height: 18),
            const Text('Choose your room source', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            ListTile(leading: const Icon(Icons.photo_camera_rounded), title: const Text('Take a photo'), onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); }),
            ListTile(leading: const Icon(Icons.photo_library_rounded), title: const Text('Choose from gallery'), onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); }),
          ]),
        ),
      ),
    );
  }

  void _onGenerate() {
    final image = _selectedImage;
    final style = _selectedStyle;
    if (!_canGenerate || image == null || style == null) return;
    int? clickX;
    int? clickY;
    if (_mode == DesignMode.addFurniture && _placement != null) {
      clickX = (_placement!.dx * _backendImageSize).round().clamp(0, _backendImageSize - 1).toInt();
      clickY = (_placement!.dy * _backendImageSize).round().clamp(0, _backendImageSize - 1).toInt();
    }
    final request = DesignRequest(
      imageFile: image,
      mode: _mode,
      style: style.backendStyle,
      customStylePrompt: style.customPromptFor(_customStyleController.text),
      description: _descriptionController.text.trim(),
      clickX: clickX,
      clickY: clickY,
    );
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => LoadingScreen(request: request)));
  }

  Widget _sectionLabel(String number, String title, String subtitle) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 28, height: 28, alignment: Alignment.center, decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, shape: BoxShape.circle), child: Text(number, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700))),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)), const SizedBox(height: 2), Text(subtitle, style: Theme.of(context).textTheme.bodySmall)])),
        ]),
      );

  Widget _photoStep() {
    if (_selectedImage == null) {
      return GestureDetector(
        onTap: _showImageSourceSheet,
        child: Container(
          height: 190,
          decoration: BoxDecoration(color: const Color(0xFF18221B), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF3A4A3E))),
          child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.add_a_photo_rounded, size: 36, color: Theme.of(context).colorScheme.primary), const SizedBox(height: 10), const Text('Tap to add a room photo'), const SizedBox(height: 4), Text('Use a clear, well-lit image', style: Theme.of(context).textTheme.bodySmall)])),
        ),
      );
    }
    if (_mode == DesignMode.addFurniture) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(borderRadius: BorderRadius.circular(22), child: PlacementPicker(imageFile: _selectedImage!, selected: _placement, onChanged: (position) => setState(() => _placement = position))),
        const SizedBox(height: 10),
        Row(children: [Expanded(child: Text(_placement == null ? 'Tap the room where the new furniture should go.' : 'Placement selected. Tap again to move it.', style: TextStyle(color: _placement == null ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12))), TextButton(onPressed: _showImageSourceSheet, child: const Text('Change'))]),
      ]);
    }
    return Stack(children: [ImageCard(localFile: _selectedImage, height: 210), Positioned(top: 10, right: 10, child: RoundIconButton(icon: Icons.edit_rounded, onPressed: _showImageSourceSheet))]);
  }

  @override
  Widget build(BuildContext context) {
    final adding = _mode == DesignMode.addFurniture;
    final missing = _missingItems;
    return Scaffold(
      appBar: AppBar(title: Text(_mode == DesignMode.addFurniture ? 'Add furniture' : 'Redesign room'), actions: [Padding(padding: const EdgeInsets.only(right: 18), child: Center(child: Text('${missing.isEmpty ? 3 : 3 - missing.length.clamp(0, 3)}/3', style: Theme.of(context).textTheme.labelMedium))) ]),
      body: RoomAiBackground(
        withGlow: false,
        child: SafeArea(child: SingleChildScrollView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, padding: const EdgeInsets.fromLTRB(20, 8, 20, 30), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Eyebrow('Design studio'),
          const SizedBox(height: 6),
          const Text('Build your next room', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          const SizedBox(height: 24),
          FrostedCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_sectionLabel('1', 'Start with a room', 'Upload a photo to begin'), _photoStep()])),
          const SizedBox(height: 14),
          FrostedCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _sectionLabel('2', 'Set the atmosphere', 'Pick a starting point or define your own'),
            Wrap(spacing: 8, runSpacing: 8, children: availableStyles.map((style) => StyleChip(style: style, isSelected: _selectedStyle?.id == style.id, onTap: () => setState(() => _selectedStyle = style))).toList()),
            if (_isCustomStyle) ...[const SizedBox(height: 14), TextField(controller: _customStyleController, minLines: 2, maxLines: 4, maxLength: _maxLength, decoration: const InputDecoration(labelText: 'Describe your custom style *', hintText: 'Warm oak, linen, sage walls, soft lighting...'))],
          ])),
          const SizedBox(height: 14),
          FrostedCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _sectionLabel('3', adding ? 'What should we add?' : 'What should change?', 'Be specific so the result feels intentional'),
            TextField(controller: _descriptionController, minLines: 4, maxLines: 7, maxLength: _maxLength, decoration: InputDecoration(hintText: adding ? 'A sculptural lounge chair by the window...' : 'Replace the sofa with a low linen sectional...')),
          ])),
          const SizedBox(height: 18),
          PrimaryButton(label: adding ? 'Add Furniture' : 'Generate Design', icon: Icons.auto_awesome_rounded, onPressed: _canGenerate ? _onGenerate : null),
          if (missing.isNotEmpty) ...[const SizedBox(height: 10), Center(child: Text('Still needed: ${missing.join(', ')}', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall))],
        ])),
      ),
      ),
    );
  }
}