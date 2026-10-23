// Represents one interior design style the user can pick (e.g. "scandinavian").
class InteriorStyle {
  final String id;    // matches the backend's style name
  final String label; // shown to user

  // True only for the "Custom" chip: the user types their own style.
  final bool isCustom;

  const InteriorStyle({
    required this.id,
    required this.label,
    this.isCustom = false,
  });

  // Value for the backend's `style` field.
  String get backendStyle => id;

  // Value for the backend's `custom_style_prompt` field (null when not needed).
  String? customPromptFor(String typedByUser) {
    if (isCustom) return typedByUser.trim();
    return null;
  }
}

// The style chips shown on the Upload screen: 3 presets + Custom.
const List<InteriorStyle> availableStyles = [
  InteriorStyle(id: 'scandinavian', label: 'Scandinavian'),
  InteriorStyle(id: 'royal', label: 'Royal'),
  InteriorStyle(id: 'industrial', label: 'Industrial'),
  InteriorStyle(id: 'custom', label: 'Custom', isCustom: true),
];