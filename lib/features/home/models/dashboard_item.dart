import 'package:flutter/foundation.dart';

/// Sample domain model displayed in the Home dashboard.
@immutable
class DashboardItem {
  const DashboardItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.updatedAt,
  });

  factory DashboardItem.fromJson(Map<String, dynamic> json) {
    return DashboardItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DashboardItem &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            title == other.title &&
            subtitle == other.subtitle &&
            category == other.category &&
            updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hash(id, title, subtitle, category, updatedAt);
}
