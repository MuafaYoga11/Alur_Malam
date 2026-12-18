import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'service/profile_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final profile = ProfileStore();
  await profile.restore();
  runApp(MyApp(profile: profile));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.profile});
  final ProfileStore? profile;
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ProfileStore _profile = widget.profile ?? ProfileStore();
  @override
  void dispose() {
    if (widget.profile == null) _profile.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Alur Malam',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: ivory,
      colorScheme: ColorScheme.fromSeed(seedColor: burgundy),
      appBarTheme: const AppBarTheme(
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
    ),
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: burgundy,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: burgundy,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: child!,
    ),
    home: ListenableBuilder(
      listenable: _profile,
      builder: (context, child) => _profile.loggedIn
          ? ListenableBuilder(
              listenable: _profile,
              builder: (context, child) => HomePage(profile: _profile),
            )
          : LoginPage(profile: _profile),
    ),
  );
}
