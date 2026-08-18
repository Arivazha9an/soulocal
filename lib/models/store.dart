import 'package:flutter/material.dart';

class Store {
  final String id;
  final String name;
  final String category;
  final IconData icon;
  final Color iconColor;
  final bool isOpen;
  final double minOrderAmount;
  final String deliveryTime;
  final double deliveryFee;
  final double rating;

  const Store({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.iconColor,
    required this.isOpen,
    required this.minOrderAmount,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.rating,
  });
}
