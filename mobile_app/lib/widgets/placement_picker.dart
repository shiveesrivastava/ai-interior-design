import 'dart:io';
import 'package:flutter/material.dart';

// Shows the room photo uncropped. The user taps it to choose where the new
// furniture should go. [selected] and the value passed to [onChanged] are
// positions from 0.0 to 1.0 (fraction of width / height), so they stay correct
// whatever size the photo is shown at.
class PlacementPicker extends StatefulWidget {
  final File imageFile;
  final Offset? selected;
  final ValueChanged<Offset> onChanged;

  const PlacementPicker({
    super.key,
    required this.imageFile,
    required this.selected,
    required this.onChanged,
  });

  @override
  State<PlacementPicker> createState() => _PlacementPickerState();
}

class _PlacementPickerState extends State<PlacementPicker> {
  double? _aspectRatio; // width / height of the photo

  @override
  void initState() {
    super.initState();
    _loadSize();
  }

  @override
  void didUpdateWidget(covariant PlacementPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageFile.path != widget.imageFile.path) {
      _aspectRatio = null;
      _loadSize();
    }
  }

  // Reads the photo's real width and height so it can be shown without
  // cropping (otherwise a tap would not match the position in the photo).
  Future<void> _loadSize() async {
    final bytes = await widget.imageFile.readAsBytes();
    final decoded = await decodeImageFromList(bytes);
    final ratio = decoded.width / decoded.height;
    decoded.dispose();
    if (!mounted) return;
    setState(() => _aspectRatio = ratio);
  }

  @override
  Widget build(BuildContext context) {
    final ratio = _aspectRatio;
    if (ratio == null) {
      return const SizedBox(
        height: 240,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    final selected = widget.selected;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 420),
        child: AspectRatio(
          aspectRatio: ratio,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) {
                    widget.onChanged(
                      Offset(
                        (details.localPosition.dx / w).clamp(0.0, 1.0),
                        (details.localPosition.dy / h).clamp(0.0, 1.0),
                      ),
                    );
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(widget.imageFile, fit: BoxFit.fill),
                      if (selected != null)
                        Positioned(
                          left: selected.dx * w - 16,
                          top: selected.dy * h - 16,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: Icon(
                              Icons.add,
                              size: 16,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}