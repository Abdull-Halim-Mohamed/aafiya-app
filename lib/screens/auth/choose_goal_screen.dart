import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';
import 'welcome_back_screen.dart';

class ChooseGoalScreen extends StatefulWidget {
  const ChooseGoalScreen({super.key});

  @override
  State<ChooseGoalScreen> createState() => _ChooseGoalScreenState();
}

class _ChooseGoalScreenState extends State<ChooseGoalScreen> {
  final PageController _ctrl = PageController(viewportFraction: 0.80);
  int _selected = 0;

  static const _goals = [
    ('shape', 'goal_shape_title', 'goal_shape_desc', 'assets/illustrations/goal_shape.svg'),
    ('lean', 'goal_lean_title', 'goal_lean_desc', 'assets/illustrations/goal_lean.svg'),
    ('lose', 'goal_lose_title', 'goal_lose_desc', 'assets/illustrations/goal_lose.svg'),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final app = context.read<AppProvider>();
    final u = app.user;
    if (u != null) {
      await app.updateUserProfile(u.copyWith(goal: _goals[_selected].$1));
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const WelcomeBackScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: Column(
                  children: [
                    Text(
                      l.t('what_is_your_goal'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.t('goal_sub'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Expanded(
                child: PageView.builder(
                  controller: _ctrl,
                  itemCount: _goals.length,
                  onPageChanged: (i) => setState(() => _selected = i),
                  itemBuilder: (context, idx) {
                    final g = _goals[idx];
                    final isActive = idx == _selected;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: isActive ? 4 : 26,
                      ),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: AafiyaColors.primaryVerticalGradient,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: AafiyaColors.primaryShadow(opacity: isActive ? 0.34 : 0.14),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: IllustrationView(
                              assetPath: g.$4,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l.t(g.$2),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            width: 48,
                            height: 2,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                          Text(
                            l.t(g.$3),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontSize: 13.5,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: GradientButton(
                  text: l.t('confirm'),
                  onPressed: _confirm,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
