import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/app_store.dart';
import 'screens/home_shell.dart';
import 'theme/app_theme.dart';
import 'widgets/app_frame.dart';
import 'widgets/common.dart';
import 'widgets/theme_reveal.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStore.instance.load();
  runApp(const TazbitApp());
}

class TazbitApp extends StatelessWidget {
  const TazbitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance.themeMode,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          title: 'تظبيط مواعيدي',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: AppStore.instance.themeMode.value,
          // أثناء الكشف الدائري المظهر بيتغيّر فوراً تحت الصورة.
          themeAnimationDuration: ThemeReveal.active
              ? Duration.zero
              : const Duration(milliseconds: 420),
          themeAnimationCurve: Curves.easeOutCubic,
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (BuildContext context, Widget? nav) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AppFrame(
                child: RepaintBoundary(
                  key: ThemeReveal.boundaryKey,
                  child: ToastHost(child: nav ?? const SizedBox.shrink()),
                ),
              ),
            );
          },
          home: const HomeShell(),
        );
      },
    );
  }
}
