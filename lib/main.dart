import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'localization/app_localizations.dart';
import 'providers/app_provider.dart';
import 'screens/splash_screen.dart';
import 'theme/aafiya_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider()..init(),
      child: const AafiyaApp(),
    ),
  );
}

class AafiyaApp extends StatelessWidget {
  const AafiyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return MaterialApp(
      title: 'AAFIYA عَافِيَة',
      debugShowCheckedModeBanner: false,
      theme: AafiyaTheme.light(isArabic: app.isArabic),
      darkTheme: AafiyaTheme.dark(isArabic: app.isArabic),
      themeMode: app.themeMode,
      locale: app.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: app.initialized
          ? const SplashScreen()
          : const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
    );
  }
}
