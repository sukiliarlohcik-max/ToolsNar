import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../widgets/glass_panel.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});
  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}
class _QrScannerScreenState extends State<QrScannerScreen> {
  String? result;
  bool handled = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('QR Scanner')),
    body: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
      Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(24), child: MobileScanner(onDetect: (capture) {
        if (handled) return;
        final code = capture.barcodes.firstOrNull?.rawValue;
        if (code != null) setState(() { result = code; handled = true; });
      }))),
      const SizedBox(height: 16),
      GlassPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Hasil scan', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SelectableText(result ?? 'Arahkan kamera ke QR code.'),
        if (result != null) Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => setState(() { result = null; handled = false; }), child: const Text('Scan lagi'))),
      ])),
    ])),
  );
}
