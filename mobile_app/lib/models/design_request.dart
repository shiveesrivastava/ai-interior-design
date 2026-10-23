import 'dart:io';

// The two things the app can ask the backend to do.
enum DesignMode {
  redesign,     // restyle the furniture already in the room
  addFurniture, // place new furniture at a spot the user taps
}

// Everything the backend needs for one generation, bundled together so it can
// travel Upload screen -> Loading screen -> API call as a single object.
class DesignRequest {
  final File imageFile;
  final DesignMode mode;

  // Value sent as the backend's `style` field
  // (scandinavian / royal / industrial / custom).
  final String style;

  // Only set when [style] is 'custom'.
  final String? customStylePrompt;

  // What exactly to change / add. Sent as `base_prompt`.
  final String description;

  // Only for add furniture: tap position in the backend's 512x512 image space.
  final int? clickX;
  final int? clickY;

  const DesignRequest({
    required this.imageFile,
    required this.mode,
    required this.style,
    required this.description,
    this.customStylePrompt,
    this.clickX,
    this.clickY,
  });

  // Value sent as the backend's `operation` field.
  String get operation =>
      mode == DesignMode.addFurniture ? 'add_furniture' : 'redesign';
}