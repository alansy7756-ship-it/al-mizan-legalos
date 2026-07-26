import 'package:equatable/equatable.dart';

class FirmModel extends Equatable {
  final int id;
  final String name;
  final String slug;
  final String? plan;
  final bool isActive;
  final bool isActivated;
  final DateTime? subscriptionEndDate;
  final Map<String, dynamic>? settings;

  const FirmModel({
    required this.id,
    required this.name,
    required this.slug,
    this.plan,
    this.isActive = true,
    this.isActivated = false,
    this.subscriptionEndDate,
    this.settings,
  });

  factory FirmModel.fromJson(Map<String, dynamic> json) {
    return FirmModel(
      id: json['id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
      plan: json['plan'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      isActivated: json['is_activated'] as bool? ?? false,
      subscriptionEndDate: json['subscription_end_date'] != null
          ? DateTime.tryParse(json['subscription_end_date'] as String)
          : null,
      settings: json['settings'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'plan': plan,
      'is_active': isActive,
      'is_activated': isActivated,
      'subscription_end_date': subscriptionEndDate?.toIso8601String(),
      'settings': settings,
    };
  }

  @override
  List<Object?> get props => [id, name, slug, plan, isActive, isActivated, subscriptionEndDate];
}
