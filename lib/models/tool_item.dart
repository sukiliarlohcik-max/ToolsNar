import 'package:flutter/material.dart';

enum ToolCategory { photo, download, media, documents, privacy, utility, ai, web, developer, maker, games, info }

class ToolItem {
  const ToolItem({
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.status,
  });

  final String name;
  final String description;
  final IconData icon;
  final ToolCategory category;
  final String status;
}
