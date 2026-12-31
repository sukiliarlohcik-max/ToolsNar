
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../widgets/glass_panel.dart';

class CodePlaygroundScreen extends StatefulWidget {
  const CodePlaygroundScreen({super.key, this.javascriptOnly = false});
  final bool javascriptOnly;
  @override
  State<CodePlaygroundScreen> createState() => _CodePlaygroundScreenState();
}
class _CodePlaygroundScreenState extends State<CodePlaygroundScreen> {
  late final WebViewController preview;
  late final TextEditingController html;
  late final TextEditingController js;
  bool hasRun = false;

  @override
  void initState() {
    super.initState();
    html = TextEditingController(text: '<h1>Hello ToolsNar!</h1>\\n<p>Edit HTML dan tekan Run Preview.</p>');
    js = TextEditingController(text: "document.getElementById('output').textContent = 'JavaScript berjalan!';");
    preview = WebViewController()..setJavaScriptMode(JavaScriptMode.unrestricted);
  }

  Future<void> runCode() async {
    final safeHtml = html.text.replaceAll('</script>', '<\\\\/script>');
    final document = '''
<!doctype html><html><head><meta name="viewport" content="width=device-width, initial-scale=1">
<style>body{font-family:system-ui;background:#0b1728;color:#eef6ff;padding:18px}#output{color:#8ed4ff;white-space:pre-wrap}pre{white-space:pre-wrap}</style>
</head><body>$safeHtml<div id="output"></div><script>
try { ${js.text} } catch(e) { document.getElementById('output').textContent = String(e); }
</script></body></html>''';
    await preview.loadHtmlString(document);
    setState(() => hasRun = true);
  }

  @override
  void dispose() { html.dispose(); js.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.javascriptOnly ? 'JavaScript Lab' : 'HTML Viewer')),
    body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
      if (!widget.javascriptOnly) ...[
        const Text('HTML / CSS', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(controller: html, minLines: 7, maxLines: 14, style: const TextStyle(fontFamily: 'monospace', fontSize: 12), decoration: const InputDecoration(hintText: 'Tulis HTML di sini')),
        const SizedBox(height: 14),
      ],
      const Text('JavaScript', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      TextField(controller: js, minLines: 5, maxLines: 12, style: const TextStyle(fontFamily: 'monospace', fontSize: 12), decoration: const InputDecoration(hintText: 'Tulis JavaScript di sini')),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: runCode, icon: const Icon(Icons.play_arrow_rounded), label: const Text('RUN PREVIEW')),
      const SizedBox(height: 14),
      const Text('PREVIEW', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
      const SizedBox(height: 8),
      SizedBox(height: 360, child: ClipRRect(borderRadius: BorderRadius.circular(22), child: ColoredBox(color: const Color(0xFF0B1728), child: hasRun ? WebViewWidget(controller: preview) : const Center(child: Text('Preview akan tampil di sini', style: TextStyle(color: Colors.white60)))))),
      const SizedBox(height: 10),
      const Text('Kode dijalankan di WebView tanpa JavaScript bridge ke aplikasi. Jalankan hanya kode yang kamu pahami; jangan tempel kode dari sumber tidak tepercaya.', style: TextStyle(fontSize: 11, color: Colors.white54, height: 1.4)),
    ]),
  );
}
