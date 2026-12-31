import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../widgets/glass_panel.dart';

class QrGeneratorScreen extends StatefulWidget {
  const QrGeneratorScreen({super.key});
  @override
  State<QrGeneratorScreen> createState() => _QrGeneratorScreenState();
}
class _QrGeneratorScreenState extends State<QrGeneratorScreen> {
  final controller = TextEditingController();
  String value = 'https://example.com';
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('QR Generator')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      GlassPanel(child: Column(children: [
        QrImageView(data: value, size: 220, backgroundColor: Colors.white),
        const SizedBox(height: 12),
        Text(value, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
      ])),
      const SizedBox(height: 16),
      TextField(controller: controller, decoration: const InputDecoration(labelText: 'Text atau URL', hintText: 'Masukkan teks / tautan')),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: () { if (controller.text.trim().isNotEmpty) setState(() => value = controller.text.trim()); }, icon: const Icon(Icons.qr_code), label: const Text('Generate QR')),
    ]),
  );
}
