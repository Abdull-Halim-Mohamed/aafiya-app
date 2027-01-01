import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../localization/app_localizations.dart';
import '../providers/app_provider.dart';
import '../theme/aafiya_colors.dart';
import '../widgets/common_widgets.dart';
import 'auth/register_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _ctrl = PageController();
  int _page = 0;

  static const _slides = [
    (
      'assets/illustrations/onboarding_goal.svg',
      'onb_1_title',
      'onb_1_desc',
    ),
    (
      'assets/illustrations/onboarding_burn.svg',
      'onb_2_title',
      'onb_2_desc',
    ),
    (
      'assets/illustrations/onboarding_eat.svg',
      'onb_3_title',
      'onb_3_desc',
    ),
    (
      'assets/illustrations/onboarding_sleep.svg',
      'onb_4_title',
      'onb_4_desc',
    ),
  ];

  Future<void> _finish() async {
    await context.read<AppProvider>().completeOnboarding();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isDark = AafiyaColors.isDark(context);
    final progress = (_page + 1) / _slides.length;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _ctrl,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, idx) {
                final slide = _slides[idx];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Curved periwinkle gradient header matching reference
                    ClipPath(
                      clipper: _WaveHeaderClipper(),
                      child: Container(
                        width: double.infinity,
                        height: MediaQuery.of(context).size.height * 0.48,
                        decoration: const BoxDecoration(
                          gradient: AafiyaColors.primaryVerticalGradient,
                        ),
                        child: SafeArea(
                          bottom: false,
                          child: Stack(
                            children: [
                              Center(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 16, bottom: 26),
                                  child: IllustrationView(
                                    assetPath: slide.$1,
                                    width: 260,
                                    height: 260,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 16,
                                child: TextButton(
                                  onPressed: _finish,
                                  child: Text(
                                    l.t('skip'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.t(slide.$2),
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            l.t(slide.$3),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontSize: 14.5,
                                  height: 1.6,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          // Bottom indicator & circular progress Next FAB matching reference
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 12, 28, 28),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(_slides.length, (i) {
                      final active = i == _page;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.only(right: 6),
                        width: active ? 22 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          gradient: active ? AafiyaColors.primaryGradient : null,
                          color: active
                              ? null
                              : (isDark
                                  ? AafiyaColors.darkBorder
                                  : const Color(0xFFDDE3EF)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    }),
                  ),
                  GestureDetector(
                    onTap: () {
                      if (_page < _slides.length - 1) {
                        _ctrl.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                        );
                      } else {
                        _finish();
                      }
                    },
                    child: SizedBox(
                      width: 66,
                      height: 66,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 66,
                            height: 66,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 2.8,
                              backgroundColor: isDark
                                  ? AafiyaColors.darkBorder
                                  : const Color(0xFFE7ECF6),
                              valueColor: const AlwaysStoppedAnimation(
                                AafiyaColors.primaryStart,
                              ),
                            ),
                          ),
                          Container(
                            width: 52,
                            height: 52,
                            decoration: const BoxDecoration(
                              gradient: AafiyaColors.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final p = Path();
    p.lineTo(0, size.height - 48);
    p.quadraticBezierTo(
      size.width * 0.28,
      size.height + 10,
      size.width * 0.62,
      size.height - 32,
    );
    p.quadraticBezierTo(
      size.width * 0.85,
      size.height - 56,
      size.width,
      size.height - 20,
    );
    p.lineTo(size.width, 0);
    p.close();
    return p;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
