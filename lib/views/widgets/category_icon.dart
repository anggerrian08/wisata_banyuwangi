import 'package:flutter/material.dart';

IconData categoryIcon(String category) {
  switch (category) {
    case 'Alam':
      return Icons.terrain;
    case 'Pantai':
      return Icons.beach_access;
    case 'Budaya':
      return Icons.theater_comedy;
    case 'Edukasi':
      return Icons.school;
    case 'Kuliner':
      return Icons.restaurant;
    default:
      return Icons.place;
  }
}
