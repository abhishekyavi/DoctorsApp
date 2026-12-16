import 'package:material_ui/material_ui.dart';

enum ServiceCategory {
  general('General', Color(0xFF2B7DE9)),
  cosmetic('Cosmetic', Color(0xFF9B5DE5)),
  orthodontics('Orthodontics', Color(0xFF2EC4B6)),
  surgery('Surgery', Color(0xFFE76F51)),
  kids('Kids', Color(0xFFF4A261));

  const ServiceCategory(this.label, this.color);

  final String label;
  final Color color;
}

class FaqItem {
  const FaqItem(this.question, this.answer);

  final String question;
  final String answer;
}

class DentalService {
  const DentalService({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.summary,
    required this.description,
    required this.durationMinutes,
    required this.price,
    required this.priceRange,
    required this.steps,
    required this.faqs,
    this.popular = false,
  });

  final int id;
  final String name;
  final ServiceCategory category;
  final IconData icon;

  /// One-line description for list cards.
  final String summary;

  /// What the treatment involves, for the detail page.
  final String description;
  final int durationMinutes;

  /// Starting price in rupees.
  final int price;

  /// Indicative range shown on the detail page, e.g. "₹1,500 – ₹2,500".
  final String priceRange;
  final List<String> steps;
  final List<FaqItem> faqs;
  final bool popular;

  String get durationLabel => durationMinutes >= 60
      ? '${durationMinutes ~/ 60} hr${durationMinutes % 60 == 0 ? '' : ' ${durationMinutes % 60} min'}'
      : '$durationMinutes min';
}
