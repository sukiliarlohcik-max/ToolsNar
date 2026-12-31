
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_panel.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.onContinue});
  final VoidCallback onContinue;
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  VideoPlayerController? _video;
  bool _videoReady = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    final controller = VideoPlayerController.asset('assets/videos/welcome.mp4');
    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0);
      await controller.play();
      if (!mounted) { await controller.dispose(); return; }
      setState(() { _video = controller; _videoReady = true; });
    } catch (_) {
      await controller.dispose();
      // The app remains usable when the optional welcome.mp4 asset is not supplied.
    }
  }

  @override
  void dispose() { _video?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(fit: StackFit.expand, children: [
      const DecoratedBox(decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF030912), Color(0xFF102C4A), Color(0xFF02060D)]))),
      if (_videoReady && _video != null)
        Opacity(opacity: .34, child: FittedBox(fit: BoxFit.cover,
          child: SizedBox(width: _video!.value.size.width, height: _video!.value.size.height,
            child: VideoPlayer(_video!)))),
      Positioned(top: -100, right: -80, child: _orb(260, AppTheme.blue.withValues(alpha: .16))),
      Positioned(bottom: 60, left: -100, child: _orb(280, const Color(0xFF9A5CFF).withValues(alpha: .12))),
      SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(24, 28, 24, 26),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Spacer(),
          Center(
            child: Container(
              width: 142,
              height: 142,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(34),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.blue.withValues(alpha: .22),
                    blurRadius: 34,
                    spreadRadius: 2,
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset('assets/images/toolsnar_logo.png', fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 28),
          const Text('WELCOME TO', style: TextStyle(letterSpacing: 4, color: AppTheme.blue, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('ToolsNar', style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: -2)),
          const SizedBox(height: 10),
          const Text('Satu aplikasi. Banyak hal bisa dilakukan.',
            style: TextStyle(fontSize: 17, color: Colors.white70)),
          const SizedBox(height: 26),
          GlassPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
            Text('KENAPA TOOLSNAR?', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5, color: AppTheme.blue)),
            SizedBox(height: 16),
            _WelcomePoint(Icons.widgets_rounded, 'Tools serbaguna', 'Foto, dokumen, utilitas, media, dan developer tools.'),
            SizedBox(height: 14),
            _WelcomePoint(Icons.cloud_outlined, 'Tanpa server pribadi', 'Menggunakan REST API pihak ketiga jika fitur membutuhkannya.'),
            SizedBox(height: 14),
            _WelcomePoint(Icons.palette_outlined, 'Tampilan bisa diatur', 'Pilih mode dan warna aksen sesuai selera.'),
            SizedBox(height: 14),
            _WelcomePoint(Icons.volunteer_activism_rounded, 'Gratis digunakan', 'ToolsNar dibuat sebagai toolbox gratis, bukan produk untuk diperjualbelikan.'),
          ])),
          const Spacer(),
          SizedBox(width: double.infinity, child: FilledButton(
            onPressed: widget.onContinue,
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 17), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
            child: const Text('MASUK KE TOOLSNAR', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.1)),
          )),
          const SizedBox(height: 10),
          const Center(child: Text('Personal toolbox • com.tools.nar', style: TextStyle(color: Colors.white38, fontSize: 11))),
        ]))),
    ]),
  );

  Widget _orb(double size, Color color) => Container(width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 35)]));
}

class _WelcomePoint extends StatelessWidget {
  const _WelcomePoint(this.icon, this.title, this.subtitle);
  final IconData icon; final String title; final String subtitle;
  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: AppTheme.blue, size: 21),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: Colors.white60, fontSize: 12, height: 1.35)),
    ])),
  ]);
}
