import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _controller = PageController(viewportFraction: 0.92);
  int _index = 0;
  late final AnimationController _bgController;
  late final AnimationController _imgAnimCtrl;

  final List<_OnboardPage> _pages = [
    _OnboardPage(
      imageAsset: 'assets/onboarding/message.png',
      title: 'Deteksi Event Otomatis',
      subtitle:
          'Aplikasi mendeteksi event dari pesan dan menambahkan ke kalender secara otomatis.',
    ),
    _OnboardPage(
      imageAsset: 'assets/onboarding/verified_user.png',
      title: 'Notifikasi Cerdas',
      subtitle:
          'Dapatkan peringatan jika ada jadwal yang bentrok dan saran penjadwalan ulang.',
    ),
    _OnboardPage(
      imageAsset: 'assets/onboarding/gift.png',
      title: 'Privasi Diutamakan',
      subtitle:
          'Teks diproses dengan aman. Anda tetap pegang kontrol atas data pribadi.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _imgAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..forward();
    _controller.addListener(() {
      final page = _controller.page ?? _index.toDouble();
      if ((page - page.round()).abs() < 0.02) {
        _imgAnimCtrl.forward(from: 0.0);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _bgController.dispose();
    _imgAnimCtrl.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const HomePage()));
  }

  void _skip() => _completeOnboarding();
  Widget _buildAnimatedBackground(Size size) {
    return AnimatedBuilder(
      animation: _bgController,
      builder: (context, child) {
        final t = _bgController.value * 2 * pi;
        return Stack(
          children: [
            Positioned(
              left: -size.width * 0.25 + sin(t) * 12,
              top: -size.width * 0.18 + cos(t * 1.1) * 10,
              child: _Blob(
                diameter: size.width * 0.7,
                colors: const [Color(0xFF1E88E5), Color(0xFF64B5F6)],
                blur: 36,
                opacity: 0.28,
              ),
            ),
            Positioned(
              right: -size.width * 0.18 + cos(t * 0.9) * 8,
              top: size.height * 0.12 + sin(t * 1.3) * 14,
              child: _Blob(
                diameter: size.width * 0.46,
                colors: const [Color(0xFF42A5F5), Color(0xFF90CAF9)],
                blur: 28,
                opacity: 0.22,
              ),
            ),
            Positioned(
              left: size.width * 0.08 + sin(t * 1.7) * 6,
              bottom: -size.height * 0.05 + cos(t * 1.2) * 10,
              child: _Blob(
                diameter: size.width * 0.32,
                colors: const [Color(0xFF64B5F6), Color(0xFFBBDEFB)],
                blur: 18,
                opacity: 0.18,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _parallaxImage(String assetPath, int pageIndex) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final page = (_controller.hasClients && _controller.page != null)
            ? _controller.page!
            : _index.toDouble();
        final delta = (pageIndex - page);
        final parallax = (delta * 28).clamp(-40.0, 40.0);
        final scale = (1 - (delta.abs() * 0.06)).clamp(0.92, 1.0);
        return Transform.translate(
          offset: Offset(parallax, 0),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: FadeTransition(
        opacity: CurvedAnimation(parent: _imgAnimCtrl, curve: Curves.easeIn),
        child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(
            CurvedAnimation(parent: _imgAnimCtrl, curve: Curves.easeOut),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.maxWidth * 0.56;
              return SizedBox(
                width: size,
                height: size,
                child: Image.asset(assetPath, fit: BoxFit.contain),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPageCard(_OnboardPage page, bool active, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: active ? 1.0 : 0.98, end: active ? 1.0 : 0.98),
      duration: const Duration(milliseconds: 260),
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 18),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _parallaxImage(page.imageAsset, index),
                const SizedBox(height: 20),
                Text(
                  page.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  page.subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_pages.length, (i) {
        final selected = i == _index;
        return GestureDetector(
          onTap: () => _controller.animateToPage(
            i,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            margin: const EdgeInsets.symmetric(horizontal: 6),
            width: selected ? 28 : 8,
            height: 8,
            decoration: BoxDecoration(
              gradient: selected
                  ? const LinearGradient(
                      colors: [Color(0xFF1E88E5), Color(0xFF64B5F6)],
                    )
                  : null,
              color: selected ? null : Colors.white.withValues(alpha: 0.34),
              borderRadius: BorderRadius.circular(8),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sz = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-0.9, -0.5),
                end: Alignment(0.8, 0.95),
                colors: [Color(0xFF1E88E5), Color(0xFF64B5F6)],
              ),
            ),
          ),
          _buildAnimatedBackground(sz),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      TextButton(
                        onPressed: _skip,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white70,
                        ),
                        child: const Text(
                          'Skip',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'v1.0',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (i) {
                      setState(() {
                        _index = i;
                        _imgAnimCtrl.forward(from: 0.0);
                      });
                    },
                    itemBuilder: (context, i) {
                      final active = i == _index;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: _buildPageCard(_pages[i], active, i),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(34),
                        ),
                        child: _buildDots(),
                      ),
                      const Spacer(),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_index == _pages.length - 1) {
                              _completeOnboarding();
                            } else {
                              _controller.nextPage(
                                duration: const Duration(milliseconds: 360),
                                curve: Curves.easeInOut,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 22),
                            backgroundColor: Colors.transparent,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1E88E5), Color(0xFF64B5F6)],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              constraints: const BoxConstraints(
                                minWidth: 88,
                                minHeight: 46,
                              ),
                              child: Text(
                                _index == _pages.length - 1
                                    ? 'Mulai'
                                    : 'Lanjut',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final double diameter;
  final List<Color> colors;
  final double blur;
  final double opacity;
  const _Blob({
    required this.diameter,
    required this.colors,
    required this.blur,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          shape: BoxShape.circle,
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: const SizedBox(),
        ),
      ),
    );
  }
}

class _OnboardPage {
  final String imageAsset;
  final String title;
  final String subtitle;
  _OnboardPage({
    required this.imageAsset,
    required this.title,
    required this.subtitle,
  });
}
