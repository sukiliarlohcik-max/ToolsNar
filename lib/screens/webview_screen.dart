
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../widgets/glass_panel.dart';

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});
  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}
class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController controller;
  final urlController = TextEditingController(text: 'https://www.google.com');
  bool loading = true;
  String currentUrl = 'https://www.google.com';

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => setState(() => loading = true),
        onPageFinished: (url) => setState(() { loading = false; currentUrl = url; urlController.text = url; }),
        onNavigationRequest: (request) {
          final uri = Uri.tryParse(request.url);
          if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) return NavigationDecision.prevent;
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(Uri.parse(currentUrl));
  }

  void openUrl() {
    var value = urlController.text.trim();
    if (!value.startsWith('http://') && !value.startsWith('https://')) value = 'https://$value';
    final uri = Uri.tryParse(value);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('URL tidak valid.')));
      return;
    }
    controller.loadRequest(uri);
  }

  @override
  void dispose() { urlController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('WebView Browser'), actions: [
      IconButton(onPressed: () => controller.reload(), icon: const Icon(Icons.refresh_rounded)),
    ]),
    body: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 10), child: Row(children: [
        Expanded(child: TextField(controller: urlController, keyboardType: TextInputType.url, onSubmitted: (_) => openUrl(), decoration: const InputDecoration(prefixIcon: Icon(Icons.language), hintText: 'https://example.com', isDense: true))),
        const SizedBox(width: 8),
        IconButton.filled(onPressed: openUrl, icon: const Icon(Icons.arrow_forward_rounded)),
      ])),
      if (loading) const LinearProgressIndicator(minHeight: 2),
      Expanded(child: WebViewWidget(controller: controller)),
    ]),
  );
}
