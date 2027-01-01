import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/sample_data.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';
import 'exercise_detail_screen.dart';

class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  final _search = TextEditingController();
  String _category = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isAr = context.watch<AppProvider>().isArabic;
    final query = _search.text.trim().toLowerCase();

    final list = SampleData.exercises.where((e) {
      final matchCat = _category == 'all' || e.category == _category;
      final matchQuery = query.isEmpty ||
          e.nameEn.toLowerCase().contains(query) ||
          e.nameAr.contains(query) ||
          e.muscleEn.toLowerCase().contains(query);
      return matchCat && matchQuery;
    }).toList();

    return Scaffold(
      appBar: AafiyaAppBar(title: l.t('exercise_library')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
            child: AafiyaTextField(
              controller: _search,
              hint: l.t('search'),
              icon: Icons.search_rounded,
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: ['all', 'fullbody', 'lowerbody', 'core'].map((cat) {
                final active = _category == cat;
                final label = cat == 'all'
                    ? l.t('all')
                    : (cat == 'fullbody'
                        ? l.t('fullbody_workout')
                        : (cat == 'lowerbody'
                            ? l.t('lowerbody_workout')
                            : l.t('ab_workout')));
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: active,
                    selectedColor: AafiyaColors.primaryStart,
                    labelStyle: TextStyle(
                      color: active ? Colors.white : AafiyaColors.textPrimary(context),
                      fontSize: 12.5,
                    ),
                    onSelected: (_) => setState(() => _category = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: list.isEmpty
                ? EmptyStateView(icon: Icons.search_off_rounded, message: l.t('no_results'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final ex = list[i];
                      return AafiyaCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExerciseDetailScreen(exercise: ex),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                gradient: AafiyaColors.primarySoftGradient(
                                    AafiyaColors.isDark(context)),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: IllustrationView(assetPath: ex.illustration),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(ex.name(isAr),
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14.5)),
                                  const SizedBox(height: 4),
                                  Text(ex.muscle(isAr),
                                      style: Theme.of(context).textTheme.labelSmall),
                                ],
                              ),
                            ),
                            Text('${ex.calories} ${l.t('kcal')}',
                                style: const TextStyle(
                                  color: AafiyaColors.secondaryStart,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                )),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
