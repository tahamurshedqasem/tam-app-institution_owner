import 'package:flutter/material.dart';

class InstitutionModel {
  final String name;
  final String type;
  final String discount;
  final IconData icon;
  final Color color;

  InstitutionModel({
    required this.name,
    required this.type,
    required this.discount,
    required this.icon,
    required this.color,
  });

  factory InstitutionModel.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] ?? 'مؤسسة';
    return InstitutionModel(
      name: json['name'] ?? '',
      type: typeName,
      discount: json['discount'] ?? '0%',
      icon: _getIconForType(typeName),
      color: _getColorForType(typeName),
    );
  }

  static IconData _getIconForType(String type) {
    if (type.contains('مستشفى')) return Icons.local_hospital;
    if (type.contains('فندق')) return Icons.hotel;
    if (type.contains('مطعم')) return Icons.restaurant;
    if (type.contains('مركز')) return Icons.fitness_center;
    return Icons.business;
  }

  static Color _getColorForType(String type) {
    if (type.contains('مستشفى')) return Colors.red;
    if (type.contains('فندق')) return Colors.blue;
    if (type.contains('مطعم')) return Colors.orange;
    if (type.contains('مركز')) return Colors.green;
    return Colors.grey;
  }
}
