import 'package:flutter/material.dart';
import '../widgets/glass_panel.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});
  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}
class _ConverterScreenState extends State<ConverterScreen> {
  final input = TextEditingController(text: '1');
  String type = 'Panjang';
  String unit = 'km ke m';
  String output = '1000';
  void convert() {
    final v = double.tryParse(input.text.replaceAll(',', '.'));
    if (v == null) { setState(() => output = 'Input tidak valid'); return; }
    double result;
    switch (unit) {
      case 'km ke m': result = v * 1000; break;
      case 'm ke km': result = v / 1000; break;
      case 'kg ke g': result = v * 1000; break;
      case 'g ke kg': result = v / 1000; break;
      case 'C ke F': result = (v * 9 / 5) + 32; break;
      default: result = (v - 32) * 5 / 9;
    }
    setState(() => output = result.toStringAsFixed(4).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), ''));
  }
  @override
  void dispose() { input.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final units = type == 'Panjang' ? ['km ke m', 'm ke km'] : type == 'Berat' ? ['kg ke g', 'g ke kg'] : ['C ke F', 'F ke C'];
    if (!units.contains(unit)) unit = units.first;
    return Scaffold(appBar: AppBar(title: const Text('Unit Converter')), body: ListView(padding: const EdgeInsets.all(20), children: [
      GlassPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('HASIL KONVERSI', style: TextStyle(color: Colors.white60, letterSpacing: 1.5)),
        const SizedBox(height: 8),
        Text(output, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
      ])),
      const SizedBox(height: 16),
      DropdownButtonFormField<String>(value: type, decoration: const InputDecoration(labelText: 'Kategori'), items: ['Panjang', 'Berat', 'Suhu'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() { type = v!; unit = v == 'Panjang' ? 'km ke m' : v == 'Berat' ? 'kg ke g' : 'C ke F'; })),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: unit, decoration: const InputDecoration(labelText: 'Konversi'), items: units.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() => unit = v!)),
      const SizedBox(height: 12),
      TextField(controller: input, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: const InputDecoration(labelText: 'Nilai')),
      const SizedBox(height: 16),
      FilledButton(onPressed: convert, child: const Text('Konversi')),
    ]));
  }
}
