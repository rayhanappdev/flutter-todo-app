import 'package:material_ui/material_ui.dart';

import '../models/task_item.dart';

/// Brand and semantic colours for KajBD (indigo + coral, distinct from
/// the teal Khata BD palette).
class AppColors {
  AppColors._();

  static const Color seed = Color(0xFF4F46E5); // indigo 600
  static const Color accent = Color(0xFFF97316); // coral orange
  static const Color success = Color(0xFF16A34A);
  static const Color danger = Color(0xFFDC2626);

  static Color priority(TaskPriority priority) => switch (priority) {
        TaskPriority.low => const Color(0xFF64748B),
        TaskPriority.medium => const Color(0xFF2563EB),
        TaskPriority.high => const Color(0xFFF59E0B),
        TaskPriority.urgent => const Color(0xFFDC2626),
      };

  /// Stable colour per category name, so custom categories get one too.
  static Color category(String name) {
    const palette = [
      Color(0xFF4F46E5),
      Color(0xFF0891B2),
      Color(0xFFDB2777),
      Color(0xFF16A34A),
      Color(0xFFF59E0B),
      Color(0xFF7C3AED),
      Color(0xFFEA580C),
      Color(0xFF0D9488),
    ];
    var hash = 0;
    for (final unit in name.toLowerCase().codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return palette[hash % palette.length];
  }
}
