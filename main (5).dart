import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ====== HALKAN WAX KA BEDDEL ======
const String kTitle = 'MY_LOVE';

// Qoraallada hadda waxay ka imanayaan faylka qoraal.txt (halkan waa kuwa agabka haddii uusan jirin)
const List<String> kTexts = [
  'Qoraal 1: halkan ku qor fariintaada',
  'Qoraal 2: ku qor wax kale',
  'Qoraal 3: iyo wax kale',
];

// Heesta (waxaad geliyaa assets/song.mp3)
const String kSong = 'song.mp3';

// Xawaaraha kor u socodka (pixel ilbiriqsi kasta). Hoos u dhig = gaabis.
const double kScrollSpeed = 50;
// ===================================

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyLoveApp());
}

class MyLoveApp extends StatelessWidget {
  const MyLoveApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const ScannerPage(),
    );
  }
}

// ---------- Background pink + wadnaha kor u duulaya ----------
class _Heart {
  final double x, size, speed, phase, sway, opacity;
  final Color color;
  _Heart(Random r)
      : x = r.nextDouble(),
        size = 14 + r.nextDouble() * 34,
        speed = (r.nextInt(3) + 1).toDouble(),
        phase = r.nextDouble(),
        sway = (r.nextInt(3) + 1).toDouble(),
        opacity = 0.25 + r.nextDouble() * 0.5,
        color = const [
          Colors.white,
          Color(0xFFFFB3D1),
          Color(0xFFFF80AB),
          Color(0xFFFF5C8D),
        ][r.nextInt(4)];
}

class HeartsBackground extends StatefulWidget {
  const HeartsBackground({super.key});
  @override
  State<HeartsBackground> createState() => _HeartsBackgroundState();
}

class _HeartsBackgroundState extends State<HeartsBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final List<_Heart> _hearts;

  @override
  void initState() {
    super.initState();
    final r = Random(7);
    _hearts = List.generate(32, (_) => _Heart(r));
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 24))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB0125A), Color(0xFFFF4D8D), Color(0xFFFF9ECD)],
        ),
      ),
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        return AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            return Stack(
              children: _hearts.map((hh) {
                final p = (_c.value * hh.speed + hh.phase) % 1.0;
                final y = h - p * (h + hh.size);
                final x = hh.x * (w - hh.size) +
                    sin(p * 2 * pi * hh.sway) * 18;
                return Positioned(
                  left: x,
                  top: y,
                  child: Opacity(
                    opacity: hh.opacity,
                    child: Icon(Icons.favorite, size: hh.size, color: hh.color),
                  ),
                );
              }).toList(),
            );
          },
        );
      }),
    );
  }
}

// ---------- Shaashadda fingerprint ----------
class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});
  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000));
    _c.addStatusListener((s) async {
      if (s == AnimationStatus.completed) {
        HapticFeedback.heavyImpact();
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ShowPage()),
        );
        if (mounted) _c.reset();
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: HeartsBackground()),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(kTitle,
                      style: TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 5,
                          color: Colors.white,
                          shadows: [
                            Shadow(blurRadius: 14, color: Color(0xFF880E4F))
                          ])),
                  const SizedBox(height: 60),
                  GestureDetector(
                    onTapDown: (_) {
                      HapticFeedback.mediumImpact();
                      _c.forward();
                    },
                    onTapUp: (_) => _c.reverse(),
                    onTapCancel: () => _c.reverse(),
                    child: AnimatedBuilder(
                      animation: _c,
                      builder: (context, _) {
                        return SizedBox(
                          width: 200,
                          height: 200,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 200,
                                height: 200,
                                child: CircularProgressIndicator(
                                  value: _c.value,
                                  strokeWidth: 6,
                                  color: Colors.white,
                                  backgroundColor: Colors.white24,
                                ),
                              ),
                              Icon(Icons.fingerprint,
                                  size: 130,
                                  color: Color.lerp(Colors.white70,
                                      Colors.white, _c.value)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Text('Far saar oo hay',
                      style: TextStyle(color: Colors.white, fontSize: 16)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Shaashadda sawirada + qoraallada kor u socda ----------
class ShowPage extends StatefulWidget {
  const ShowPage({super.key});
  @override
  State<ShowPage> createState() => _ShowPageState();
}

class _ShowPageState extends State<ShowPage> {
  final AudioPlayer _player = AudioPlayer();
  final ScrollController _scroll = ScrollController();
  List<String> _texts = [];
  List<String> _imgs = [];

  @override
  void initState() {
    super.initState();
    _startSong();
    _load();
  }

  Future<void> _load() async {
    final texts = <String>[];
    try {
      final s = await rootBundle.loadString('assets/qoraal.txt');
      texts.addAll(
          s.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty));
    } catch (_) {}
    if (texts.isEmpty) texts.addAll(kTexts);
    final imgs = <String>[];
    for (int i = 1; i <= 10; i++) {
      final p = 'assets/img$i.jpg';
      try {
        await rootBundle.load(p);
        imgs.add(p);
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _texts = texts;
      _imgs = imgs;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _startScroll());
  }

  Future<void> _startSong() async {
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource(kSong));
    } catch (_) {}
  }

  Future<void> _startScroll() async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted || !_scroll.hasClients) return;
    final max = _scroll.position.maxScrollExtent;
    final seconds = (max / kScrollSpeed).clamp(5, 3000).toInt();
    await _scroll.animateTo(max,
        duration: Duration(seconds: seconds), curve: Curves.linear);
  }

  @override
  void dispose() {
    _player.stop();
    _player.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final items = <Widget>[];

    items.add(const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Icon(Icons.favorite, color: Colors.white, size: 70),
    ));

    final n = _texts.length > _imgs.length ? _texts.length : _imgs.length;
    for (int i = 0; i < n; i++) {
      if (i < _imgs.length) {
        items.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: const [
                BoxShadow(
                    blurRadius: 18,
                    color: Color(0x88880E4F),
                    offset: Offset(0, 8))
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(_imgs[i], fit: BoxFit.cover),
            ),
          ),
        ));
      }
      if (i < _texts.length) {
        items.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 28),
          child: Text(
            _texts[i],
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.4,
              shadows: [Shadow(blurRadius: 12, color: Color(0xFF880E4F))],
            ),
          ),
        ));
      }
    }

    items.add(const Padding(
      padding: EdgeInsets.symmetric(vertical: 30),
      child: Icon(Icons.favorite, color: Colors.white, size: 90),
    ));

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: HeartsBackground()),
          SingleChildScrollView(
            controller: _scroll,
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              children: [
                SizedBox(height: h),
                ...items,
                SizedBox(height: h),
              ],
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
