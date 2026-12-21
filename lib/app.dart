import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';

class ShagafApp extends StatelessWidget {
  const ShagafApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'فرقة الشغف',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.light,

      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      home: const Scaffold(
        body: Center(
          child: Text(
            'مرحباً بك في تطبيق فرقة الشغف',
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}
