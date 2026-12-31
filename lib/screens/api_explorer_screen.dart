
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/siputzx_endpoints.dart';
import '../widgets/glass_panel.dart';
import '../theme/app_theme.dart';

class ApiExplorerScreen extends StatefulWidget {
  const ApiExplorerScreen({super.key, this.initialPath});
  final String? initialPath;
  @override
  State<ApiExplorerScreen> createState() => _ApiExplorerScreenState();
}
class _ApiExplorerScreenState extends State<ApiExplorerScreen> {
  final params = TextEditingController(text: '{"query":"hello"}');
  final apiKey = TextEditingController();
  final dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 20), receiveTimeout: const Duration(seconds: 45)));
  SiputzxEndpoint selected = siputzxEndpoints.first;
  String result = 'Pilih endpoint, isi parameter JSON, lalu tekan RUN.';
  bool loading = false;
  String? error;
  Uint8List? imageResult;

  @override
  void initState() {
    super.initState();
    final path = widget.initialPath;
    if (path != null) {
      selected = siputzxEndpoints.firstWhere((e) => e.path == path, orElse: () => siputzxEndpoints.first);
      params.text = selected.hint.startsWith('{') ? selected.hint : '{}';
    }
  }

  @override
  void dispose() { params.dispose(); apiKey.dispose(); dio.close(); super.dispose(); }

  Future<void> runRequest() async {
    setState(() { loading = true; error = null; imageResult = null; result = 'Menghubungi API...'; });
    try {
      final decoded = jsonDecode(params.text.trim().isEmpty ? '{}' : params.text);
      if (decoded is! Map<String, dynamic>) throw const FormatException('Parameter harus berupa JSON object.');
      final uri = Uri.https('api.siputzx.my.id', selected.path);
      final headers = <String, dynamic>{'Accept': 'application/json'};
      if (apiKey.text.trim().isNotEmpty) headers['x-api-key'] = apiKey.text.trim();
      final Response<List<int>> response;
      final options = Options(headers: headers, responseType: ResponseType.bytes);
      if (selected.method == 'POST') {
        response = await dio.postUri<List<int>>(uri, data: decoded, options: options);
      } else {
        final query = decoded.map((k, v) => MapEntry(k, v?.toString() ?? ''));
        response = await dio.getUri<List<int>>(uri.replace(queryParameters: query.isEmpty ? null : query), options: options);
      }
      final contentType = response.headers.value(Headers.contentTypeHeader) ?? '';
      final bytes = Uint8List.fromList(response.data ?? <int>[]);
      if (contentType.startsWith('image/')) {
        setState(() { imageResult = bytes; result = 'Image response • ${bytes.length} bytes'; });
      } else {
        final raw = utf8.decode(bytes, allowMalformed: true);
        dynamic decodedResponse;
        try { decodedResponse = jsonDecode(raw); } catch (_) { decodedResponse = raw; }
        final pretty = decodedResponse is String ? decodedResponse : const JsonEncoder.withIndent('  ').convert(decodedResponse);
        setState(() => result = pretty);
      }
    } on DioException catch (e) {
      final body = e.response?.data;
      var bodyText = e.message ?? 'Request gagal';
      if (body is List<int>) {
        final raw = utf8.decode(body, allowMalformed: true);
        try { bodyText = const JsonEncoder.withIndent('  ').convert(jsonDecode(raw)); } catch (_) { bodyText = raw; }
      } else if (body is Map || body is List) {
        bodyText = const JsonEncoder.withIndent('  ').convert(body);
      }
      setState(() { error = 'HTTP ${e.response?.statusCode ?? '-'}'; result = bodyText; });
    } catch (e) {
      setState(() { error = 'Request gagal'; result = e.toString(); });
    } finally { if (mounted) setState(() => loading = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('API Explorer'), actions: [
      IconButton(tooltip: 'Dokumentasi API', onPressed: () => launchUrl(Uri.parse('https://app.siputzx.my.id/endpoints'), mode: LaunchMode.externalApplication), icon: const Icon(Icons.menu_book_rounded)),
    ]),
    body: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 28), children: [
      const Text('Siputzx API', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
      const SizedBox(height: 5),
      const Text('Pilih dari endpoint yang tersedia. Parameter mengikuti dokumentasi resmi.', style: TextStyle(color: Colors.white60)),
      const SizedBox(height: 16),
      GlassPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('ENDPOINT', style: TextStyle(fontSize: 11, letterSpacing: 1.4, color: AppTheme.blue, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        DropdownButtonFormField<SiputzxEndpoint>(
          value: selected,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Pilih endpoint'),
          items: siputzxEndpoints.map((e) => DropdownMenuItem(value: e, child: Text('${e.category} · ${e.name}', overflow: TextOverflow.ellipsis))).toList(),
          onChanged: (v) { if (v != null) setState(() { selected = v; params.text = selected.hint.startsWith('{') ? selected.hint : '{}'; imageResult = null; }); },
        ),
        const SizedBox(height: 12),
        Text('${selected.method}  https://api.siputzx.my.id${selected.path}', style: const TextStyle(fontSize: 11, color: AppTheme.blue)),
        const SizedBox(height: 12),
        TextField(controller: params, minLines: 3, maxLines: 7, style: const TextStyle(fontFamily: 'monospace', fontSize: 12), decoration: InputDecoration(labelText: selected.method == 'POST' ? 'Request body JSON' : 'Query parameters JSON', hintText: selected.hint, helperText: selected.hint)),
        const SizedBox(height: 10),
        TextField(controller: apiKey, obscureText: true, decoration: const InputDecoration(labelText: 'API key (opsional)', prefixIcon: Icon(Icons.key_rounded))),
        const SizedBox(height: 14),
        SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: loading ? null : runRequest, icon: loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.play_arrow_rounded), label: Text(loading ? 'RUNNING...' : 'RUN REQUEST'))),
      ])),
      const SizedBox(height: 16),
      GlassPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Expanded(child: Text('RESPONSE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1))), if (error != null) Text(error!, style: const TextStyle(color: Colors.orangeAccent, fontSize: 12))]),
        const SizedBox(height: 10),
        if (imageResult != null) ...[
          ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.memory(imageResult!, fit: BoxFit.contain)),
          const SizedBox(height: 8),
        ],
        SelectableText(result, style: const TextStyle(fontFamily: 'monospace', fontSize: 11, height: 1.45)),
      ])),
      const SizedBox(height: 12),
      const Text('Catatan: API dapat membatasi request, memerlukan API key, atau mengembalikan error dari layanan sumber. Jangan masukkan data pribadi atau rahasia ke request.', style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.4)),
    ]),
  );
}
