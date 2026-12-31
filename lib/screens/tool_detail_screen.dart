import 'package:flutter/material.dart';
import '../models/tool_item.dart';
import '../widgets/glass_panel.dart';
import '../theme/app_theme.dart';

class ToolDetailScreen extends StatelessWidget {
  const ToolDetailScreen({super.key, required this.tool});
  final ToolItem tool;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tool.name)),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      GlassPanel(child: Column(children: [
        Icon(tool.icon, size: 56, color: AppTheme.blue),
        const SizedBox(height: 14),
        Text(tool.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22)),
        const SizedBox(height: 8),
        Text(tool.description, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 18),
        Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: AppTheme.blue.withOpacity(.16), borderRadius: BorderRadius.circular(30)), child: Text(tool.status, style: const TextStyle(color: AppTheme.blue, fontWeight: FontWeight.w600, fontSize: 12))),
      ])),
      const SizedBox(height: 16),
      const GlassPanel(child: Text('Modul ini sudah disiapkan di katalog ToolsNar. Fitur yang memerlukan layanan AI, API, atau integrasi platform akan diaktifkan setelah penyedia layanan dan aturan penggunaannya ditentukan. ToolsNar tidak akan mengklaim proses berhasil jika fitur belum benar-benar tersedia.', style: TextStyle(height: 1.5))),
    ]),
  );
}
