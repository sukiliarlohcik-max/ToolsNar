import 'package:flutter/material.dart';
import '../widgets/glass_panel.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});
  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}
class _CalculatorScreenState extends State<CalculatorScreen> {
  final a = TextEditingController();
  final b = TextEditingController();
  String op = '+';
  String result = '0';
  void calculate() {
    final x = double.tryParse(a.text.replaceAll(',', '.'));
    final y = double.tryParse(b.text.replaceAll(',', '.'));
    if (x == null || y == null) { setState(() => result = 'Input tidak valid'); return; }
    if (op == '÷' && y == 0) { setState(() => result = 'Tidak bisa dibagi 0'); return; }
    final n = switch (op) { '+' => x + y, '−' => x - y, '×' => x * y, _ => x / y };
    setState(() => result = n.isFinite ? (n == n.roundToDouble() ? n.toInt().toString() : n.toStringAsFixed(6).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')) : 'Error');
  }
  @override
  void dispose() { a.dispose(); b.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Calculator')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      GlassPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('RESULT', style: TextStyle(color: Colors.white60, letterSpacing: 2)),
        const SizedBox(height: 8),
        Text(result, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
      ])),
      const SizedBox(height: 16),
      TextField(controller: a, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: const InputDecoration(labelText: 'Angka pertama')),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: op, decoration: const InputDecoration(labelText: 'Operasi'), items: ['+', '−', '×', '÷'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) { if (v != null) setState(() => op = v); }),
      const SizedBox(height: 12),
      TextField(controller: b, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), decoration: const InputDecoration(labelText: 'Angka kedua')),
      const SizedBox(height: 16),
      FilledButton(onPressed: calculate, child: const Text('Hitung')),
    ]),
  );
}
