
import 'dart:async';
import 'package:battery_plus/battery_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../data/tool_catalog.dart';
import '../models/tool_item.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_panel.dart';
import 'tool_detail_screen.dart';
import 'qr_generator_screen.dart';
import 'qr_scanner_screen.dart';
import 'calculator_screen.dart';
import 'converter_screen.dart';
import 'api_explorer_screen.dart';
import 'webview_screen.dart';
import 'code_playground_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.themeMode, required this.accent,
    required this.onThemeChanged, required this.onAccentChanged});
  final ThemeMode themeMode;
  final Color accent;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ValueChanged<Color> onAccentChanged;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  String _query = '';
  ToolCategory? _category;
  final _deviceInfo = DeviceInfoPlugin();
  final _battery = Battery();
  final _dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 8), receiveTimeout: const Duration(seconds: 8)));
  AndroidDeviceInfo? _android;
  int? _batteryLevel;
  String _weather = 'Memuat cuaca...';
  String _weatherDetail = 'Purbalingga · Open-Meteo';
  bool _weatherLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDevice();
    _loadWeather();
  }

  Future<void> _loadDevice() async {
    try {
      final info = await _deviceInfo.androidInfo;
      final level = await _battery.batteryLevel;
      if (mounted) setState(() { _android = info; _batteryLevel = level; });
    } catch (_) {}
  }

  Future<void> _loadWeather() async {
    if (_weatherLoading) return;
    setState(() => _weatherLoading = true);
    try {
      // Approximate Purbalingga city coordinates. No personal GPS permission is requested.
      final response = await _dio.get('https://api.open-meteo.com/v1/forecast',
        queryParameters: {'latitude': -7.388, 'longitude': 109.363, 'current': 'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m', 'timezone': 'Asia/Jakarta'});
      final current = response.data['current'];
      final code = (current['weather_code'] as num).toInt();
      if (mounted) setState(() {
        _weather = '${current['temperature_2m']}°C · ${_weatherName(code)}';
        _weatherDetail = 'Purbalingga · Kelembapan ${current['relative_humidity_2m']}% · Angin ${current['wind_speed_10m']} km/jam';
      });
    } catch (_) {
      if (mounted) setState(() { _weather = 'Cuaca tidak tersedia'; _weatherDetail = 'Periksa koneksi internet lalu coba lagi.'; });
    } finally { if (mounted) setState(() => _weatherLoading = false); }
  }

  String _weatherName(int code) {
    if (code == 0) return 'Cerah';
    if (code <= 3) return 'Berawan';
    if (code <= 48) return 'Berkabut';
    if (code <= 67) return 'Hujan';
    if (code <= 77) return 'Salju';
    if (code <= 82) return 'Hujan';
    if (code <= 86) return 'Hujan salju';
    if (code >= 95) return 'Badai petir';
    return 'Berawan';
  }

  @override
  void dispose() { _dio.close(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final filtered = toolCatalog.where((tool) {
      final matches = tool.name.toLowerCase().contains(_query.toLowerCase()) || tool.description.toLowerCase().contains(_query.toLowerCase());
      return matches && (_category == null || tool.category == _category);
    }).toList();
    final pages = [
      _dashboard(context),
      _infoPage(),
      _creatorPage(),
      _appearancePage(),
    ];
    return Scaffold(
      extendBody: true,
      body: Stack(children: [
        const _AmbientBackground(),
        SafeArea(child: IndexedStack(index: _tab, children: pages)),
      ]),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(13, 0, 13, 10),
        child: GlassPanel(padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 5), radius: 28,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _nav(Icons.space_dashboard_rounded, 'Dashboard', 0),
            _nav(Icons.info_outline_rounded, 'Info', 1),
            _nav(Icons.groups_2_rounded, 'Creator', 2),
            _nav(Icons.palette_outlined, 'Tema', 3),
          ])),
      ),
    );
  }

  Widget _nav(IconData icon, String label, int index) => Expanded(
    child: InkWell(borderRadius: BorderRadius.circular(22), onTap: () => setState(() => _tab = index),
      child: AnimatedContainer(duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(horizontal: 3), padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          color: _tab == index ? widget.accent.withValues(alpha: .18) : Colors.transparent,
          border: _tab == index ? Border.all(color: widget.accent.withValues(alpha: .45)) : null,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 21, color: _tab == index ? widget.accent : Theme.of(context).iconTheme.color?.withValues(alpha: .58)),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 10, fontWeight: _tab == index ? FontWeight.bold : FontWeight.normal,
            color: _tab == index ? widget.accent : Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: .65))),
        ]))),
  );

  Widget _dashboard(BuildContext context) {
    final now = DateTime.now();
    const days = ['Senin','Selasa','Rabu','Kamis','Jumat','Sabtu','Minggu'];
    const months = ['Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'];
    return ListView(padding: const EdgeInsets.fromLTRB(18, 14, 18, 112), children: [
      Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Image.asset(
            'assets/images/toolsnar_logo.png',
            width: 46,
            height: 46,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 11),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('TOOLSNAR', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 17)),
          Text('YOUR EVERYDAY TOOLBOX', style: TextStyle(fontSize: 9, letterSpacing: 1.3, color: Colors.white60)),
        ])),
        IconButton(onPressed: () => setState(() => _tab = 3), icon: const Icon(Icons.palette_outlined)),
      ]),
      const SizedBox(height: 20),
      GlassPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('DASHBOARD', style: TextStyle(color: widget.accent, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Selamat datang 👋', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text('${days[now.weekday-1]}, ${now.day} ${months[now.month-1]} ${now.year}',
          style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 15),
        Row(children: [
          Icon(Icons.cloud_rounded, color: widget.accent, size: 30),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_weather, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            Text(_weatherDetail, style: const TextStyle(color: Colors.white60, fontSize: 11)),
          ])),
          IconButton(onPressed: _weatherLoading ? null : _loadWeather, icon: const Icon(Icons.refresh_rounded)),
        ]),
      ])),
      const SizedBox(height: 16),
      _sectionTitle('Device dashboard'),
      const SizedBox(height: 10),
      _devicePanel(context),
      const SizedBox(height: 19),
      Row(children: [
        const Expanded(child: Text('Quick Actions', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19))),
        Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), color: widget.accent.withValues(alpha: .14), border: Border.all(color: widget.accent.withValues(alpha: .45))),
          child: Text('TOOLS', style: TextStyle(color: widget.accent, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1))),
      ]),
      const SizedBox(height: 10),
      GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.55, children: [
          _quick('Photo Tools', 'Edit and enhance', Icons.photo_filter_rounded, () => _openTool(toolCatalog.firstWhere((t) => t.name == 'Object Remover'))),
          _quick('Downloader', 'Public media', Icons.download_rounded, () => _openTool(toolCatalog.firstWhere((t) => t.name == 'Media Downloader'))),
          _quick('Stream Hub', 'Discover media', Icons.play_circle_fill_rounded, () => _openTool(toolCatalog.firstWhere((t) => t.name == 'Stream Hub'))),
          _quick('Developer', 'HTML, JS, API', Icons.code_rounded, () => _openTool(toolCatalog.firstWhere((t) => t.name == 'API Explorer'))),
        ]),
      const SizedBox(height: 17),
      _sectionTitle('Explore all tools', action: () => _showAllTools(context)),
      const SizedBox(height: 9),
      ...toolCatalog.take(5).map(_toolTile),
    ]);
  }

  Widget _devicePanel(BuildContext context) {
    final d = _android;
    final ram = d == null || d.physicalRamSize <= 0 ? 'Tidak tersedia' : '${(d.physicalRamSize / 1024).toStringAsFixed(1)} GB';
    final storage = d == null || d.totalDiskSize <= 0 ? 'Tidak tersedia' : '${(d.totalDiskSize / (1024*1024*1024)).toStringAsFixed(1)} GB';
    final values = <List<String>>[
      ['Device', d == null ? 'Membaca perangkat...' : '${d.manufacturer} ${d.model}'],
      ['Chipset / SoC*', d == null ? '...' : (d.hardware.isNotEmpty ? d.hardware : d.product)],
      ['Hardware', d?.hardware ?? '...'],
      ['GPU', 'Tidak diekspos Android API standar'],
      ['RAM fisik', ram],
      ['Storage total', storage],
      ['Android', d == null ? '...' : '${d.version.release} (API ${d.version.sdkInt})'],
      ['Build', d?.display ?? '...'],
      ['ABI', d?.supportedAbis.join(', ') ?? '...'],
      ['Battery', _batteryLevel == null ? '...' : '$_batteryLevel%'],
      ['Screen', '${MediaQuery.sizeOf(context).width.toStringAsFixed(0)} × ${MediaQuery.sizeOf(context).height.toStringAsFixed(0)} dp'],
    ];
    return GlassPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(Icons.memory_rounded, color: widget.accent), const SizedBox(width: 9), const Expanded(child: Text('DEVICE INFORMATION', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2, fontSize: 12))), IconButton(onPressed: _loadDevice, icon: const Icon(Icons.refresh_rounded, size: 19))]),
      const SizedBox(height: 5),
      ...values.map((v) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 104, child: Text(v[0], style: const TextStyle(color: Colors.white60, fontSize: 11))),
        const SizedBox(width: 8),
        Expanded(child: Text(v[1], textAlign: TextAlign.end, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
      ]))),
      const SizedBox(height: 5),
      const Text('Catatan: Android tidak menyediakan nama GPU secara universal. Nilai SoC diambil dari hardware string perangkat; GPU tidak ditebak.', style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.35)),
    ]));
  }

  Widget _infoPage() => ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 110), children: [
    const Text('Informasi & Peraturan', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
    const SizedBox(height: 6),
    const Text('Baca sebelum menggunakan ToolsNar.', style: TextStyle(color: Colors.white60)),
    const SizedBox(height: 16),
    GlassPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _infoHeading(Icons.info_rounded, 'Tentang ToolsNar'),
      const SizedBox(height: 8),
      const Text('ToolsNar adalah aplikasi toolbox serbaguna yang menggabungkan utilitas, media, alat developer, dan fitur kreatif dalam satu aplikasi. Aplikasi ini tidak memakai server pribadi; fitur online menggunakan REST API pihak ketiga.'),
      const SizedBox(height: 16),
      _infoHeading(Icons.volunteer_activism_rounded, '100% Gratis'),
      const SizedBox(height: 8),
      const Text('ToolsNar dibuat untuk digunakan secara gratis. Dilarang menjual aplikasi, memungut biaya atas salinan aplikasi ini, atau mengaku sebagai pembuat resminya tanpa izin pembuat.'),
      const SizedBox(height: 16),
      _infoHeading(Icons.rule_rounded, 'Peraturan penggunaan'),
      const SizedBox(height: 8),
      const _Rule('1', 'Jangan menjual atau memperdagangkan aplikasi ToolsNar.'),
      const _Rule('2', 'Jangan gunakan fitur downloader untuk mengambil konten tanpa hak atau izin.'),
      const _Rule('3', 'Hormati privasi, hak cipta, dan ketentuan platform sumber.'),
      const _Rule('4', 'Jangan mengirim kata sandi, token, atau data pribadi ke API yang tidak tepercaya.'),
      const _Rule('5', 'Gunakan fitur developer untuk kode yang kamu pahami dan percayai.'),
      const _Rule('6', 'API pihak ketiga dapat berubah, membatasi request, atau berhenti beroperasi.'),
      const SizedBox(height: 12),
      const Text('ToolsNar bukan layanan resmi YouTube, TikTok, Instagram, Telegram, atau penyedia API pihak ketiga.', style: TextStyle(color: Colors.white60, fontSize: 11)),
    ])),
    const SizedBox(height: 12),
    GlassPanel(child: Row(children: [
      Icon(Icons.verified_user_outlined, color: widget.accent, size: 28),
      const SizedBox(width: 12),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Tidak memakai server pribadi', style: TextStyle(fontWeight: FontWeight.bold)),
        Text('Koneksi online dilakukan langsung ke layanan API terkait.', style: TextStyle(color: Colors.white60, fontSize: 11)),
      ])),
    ])),
  ]);

  Widget _creatorPage() => ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 110), children: [
    const Text('Creator & Community', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
    const SizedBox(height: 6),
    const Text('Tentang pembuat dan alasan ToolsNar dibuat.', style: TextStyle(color: Colors.white60)),
    const SizedBox(height: 16),
    GlassPanel(child: Column(children: [
      Container(width: 76, height: 76, decoration: BoxDecoration(shape: BoxShape.circle, color: widget.accent.withValues(alpha: .16), border: Border.all(color: widget.accent.withValues(alpha: .5))),
        child: Icon(Icons.person_rounded, size: 42, color: widget.accent)),
      const SizedBox(height: 12),
      const Text('Nama Pembuat', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
      const Text('ToolsNar Creator', style: TextStyle(color: Colors.white54, fontSize: 12)),
      const SizedBox(height: 18),
      const Divider(color: Colors.white12),
      const Align(alignment: Alignment.centerLeft, child: Text('TUJUAN APLIKASI', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 11))),
      const SizedBox(height: 8),
      const Text('ToolsNar dibuat untuk menyediakan kumpulan alat digital yang praktis, mudah diakses, dan gratis. Tujuannya menyederhanakan kebutuhan harian tanpa harus memasang banyak aplikasi berbeda.'),
    ])),
    const SizedBox(height: 12),
    GlassPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('MEDIA SOSIAL PEMBUAT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 11)),
      const SizedBox(height: 8),
      const Text('Tautan media sosial belum diatur. Nama dan tautan bisa diisi di konfigurasi creator sebelum rilis publik.', style: TextStyle(color: Colors.white60, fontSize: 12)),
      const SizedBox(height: 8),
      _socialRow(Icons.camera_alt_rounded, 'Instagram', 'Belum diatur'),
      _socialRow(Icons.send_rounded, 'Telegram', 'Belum diatur'),
      _socialRow(Icons.play_circle_fill_rounded, 'YouTube', 'Belum diatur'),
    ])),
  ]);

  Widget _appearancePage() {
    const colors = [Color(0xFF62A8FF), Color(0xFF35D6C5), Color(0xFFB67CFF), Color(0xFFFF6B9A), Color(0xFFFFB84D), Color(0xFF9DE36A), Color(0xFFE7E7F0), Color(0xFFFF5B50)];
    return ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 110), children: [
      const Text('Appearance Studio', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      const Text('Atur tampilan ToolsNar sesuai selera.', style: TextStyle(color: Colors.white60)),
      const SizedBox(height: 16),
      GlassPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('MODE TAMPILAN', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 11)),
        const SizedBox(height: 10),
        ...[
          [ThemeMode.dark, Icons.dark_mode_rounded, 'Dark Glass'],
          [ThemeMode.light, Icons.light_mode_rounded, 'Light Glass'],
          [ThemeMode.system, Icons.settings_suggest_rounded, 'Ikuti Sistem'],
        ].map((item) => RadioListTile<ThemeMode>(contentPadding: EdgeInsets.zero, value: item[0] as ThemeMode, groupValue: widget.themeMode,
          onChanged: (v) { if (v != null) widget.onThemeChanged(v); },
          title: Text(item[2] as String), secondary: Icon(item[1] as IconData, color: widget.accent))),
      ])),
      const SizedBox(height: 12),
      GlassPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('ACCENT COLOR', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1, fontSize: 11)),
        const SizedBox(height: 8),
        const Text('Warna ikon, tombol, dan highlight.', style: TextStyle(color: Colors.white60, fontSize: 12)),
        const SizedBox(height: 16),
        Wrap(spacing: 13, runSpacing: 13, children: colors.map((c) => InkWell(onTap: () => widget.onAccentChanged(c),
          borderRadius: BorderRadius.circular(30), child: Container(width: 39, height: 39,
            decoration: BoxDecoration(shape: BoxShape.circle, color: c,
              border: Border.all(color: widget.accent == c ? Colors.white : Colors.transparent, width: 3),
              boxShadow: [if (widget.accent == c) BoxShadow(color: c.withValues(alpha: .5), blurRadius: 12)]),
            child: widget.accent == c ? const Icon(Icons.check, color: Colors.black, size: 20) : null))).toList()),
      ])),
      const SizedBox(height: 12),
      GlassPanel(child: Row(children: [
        Icon(Icons.preview_rounded, color: widget.accent, size: 26),
        const SizedBox(width: 12),
        const Expanded(child: Text('Perubahan warna diterapkan langsung tanpa perlu restart.', style: TextStyle(fontSize: 12, color: Colors.white70))),
      ])),
    ]);
  }

  Widget _sectionTitle(String title, {VoidCallback? action}) => Row(children: [
    Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
    if (action != null) TextButton(onPressed: action, child: const Text('Lihat semua')),
  ]);

  Widget _quick(String title, String subtitle, IconData icon, VoidCallback onTap) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20),
    child: GlassPanel(child: Row(children: [
      Container(width: 40, height: 40, decoration: BoxDecoration(color: widget.accent.withValues(alpha: .17), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: widget.accent)),
      const SizedBox(width: 9),
      Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.white60)),
      ])),
    ])));

  Widget _toolTile(ToolItem tool) => Padding(padding: const EdgeInsets.only(bottom: 9), child: InkWell(onTap: () => _openTool(tool), borderRadius: BorderRadius.circular(18),
    child: GlassPanel(child: Row(children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(color: widget.accent.withValues(alpha: .14), borderRadius: BorderRadius.circular(13)), child: Icon(tool.icon, color: widget.accent)),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tool.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(tool.description, style: const TextStyle(fontSize: 10, color: Colors.white60)),
      ])),
      const Icon(Icons.chevron_right_rounded, color: Colors.white54),
    ]))));

  Widget _infoHeading(IconData icon, String title) => Row(children: [Icon(icon, color: widget.accent), const SizedBox(width: 9), Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))]);
  Widget _socialRow(IconData icon, String name, String value) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(children: [Icon(icon, color: widget.accent, size: 19), const SizedBox(width: 10), Expanded(child: Text(name)), Text(value, style: const TextStyle(color: Colors.white54, fontSize: 11))]));
  void _showAllTools(BuildContext context) => Navigator.push(context, MaterialPageRoute(builder: (_) => _AllToolsPage(accent: widget.accent, onOpen: _openTool)));
  void _openTool(ToolItem tool) {
    if (tool.name == 'API Explorer') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ApiExplorerScreen()));
    } else if (tool.name == 'Stream Hub' || tool.name == 'YouTube Search') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ApiExplorerScreen(initialPath: '/api/s/youtube')));
    } else if (tool.name == 'SoundCloud Search') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ApiExplorerScreen(initialPath: '/api/s/soundcloud')));
    } else if (tool.name == 'Media Downloader') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ApiExplorerScreen(initialPath: '/api/d/tiktok')));
    } else if (tool.name == 'WebView Browser') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const WebViewScreen()));
    } else if (tool.name == 'HTML Viewer') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CodePlaygroundScreen()));
    } else if (tool.name == 'JavaScript Lab') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CodePlaygroundScreen(javascriptOnly: true)));
    } else if (tool.name == 'QR Generator') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const QrGeneratorScreen()));
    } else if (tool.name == 'QR Scanner') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const QrScannerScreen()));
    } else if (tool.name == 'Calculator') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CalculatorScreen()));
    } else if (tool.name == 'Unit Converter') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ConverterScreen()));
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (_) => ToolDetailScreen(tool: tool)));
    }
  }
}

class _Rule extends StatelessWidget {
  const _Rule(this.number, this.text);
  final String number, text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(number, style: const TextStyle(color: AppTheme.blue, fontWeight: FontWeight.bold)),
    const SizedBox(width: 9),
    Expanded(child: Text(text)),
  ]));
}

class _AllToolsPage extends StatefulWidget {
  const _AllToolsPage({required this.accent, required this.onOpen});
  final Color accent; final ValueChanged<ToolItem> onOpen;
  @override
  State<_AllToolsPage> createState() => _AllToolsPageState();
}
class _AllToolsPageState extends State<_AllToolsPage> {
  String query = ''; ToolCategory? category;
  @override
  Widget build(BuildContext context) {
    final list = toolCatalog.where((t) => (t.name.toLowerCase().contains(query.toLowerCase()) || t.description.toLowerCase().contains(query.toLowerCase())) && (category == null || category == t.category)).toList();
    return Scaffold(appBar: AppBar(title: const Text('All Tools')), body: ListView(padding: const EdgeInsets.all(16), children: [
      TextField(onChanged: (v) => setState(() => query = v), decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Cari tools...')),
      const SizedBox(height: 10),
      Wrap(spacing: 7, children: [ChoiceChip(label: const Text('All'), selected: category == null, onSelected: (_) => setState(() => category = null)), ...ToolCategory.values.map((c) => ChoiceChip(label: Text(categoryName(c)), selected: category == c, onSelected: (_) => setState(() => category = c)))]),
      const SizedBox(height: 12),
      ...list.map((t) => ListTile(leading: Icon(t.icon, color: widget.accent), title: Text(t.name), subtitle: Text(t.description), onTap: () => widget.onOpen(t))),
    ]));
  }
}

class _AmbientBackground extends StatelessWidget {
  const _AmbientBackground();
  @override
  Widget build(BuildContext context) => Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: Theme.of(context).brightness == Brightness.dark
        ? const [Color(0xFF050A12), Color(0xFF10253B), Color(0xFF03070D)]
        : const [Color(0xFFEAF4FF), Color(0xFFC9E2FF), Color(0xFFF7FAFF)]))));
}
