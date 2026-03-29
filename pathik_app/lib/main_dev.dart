import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/app_config.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options_dev.dart';
import 'shared/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppConfig.setInstance(AppConfig.dev);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  await Firebase.initializeApp(
    options: DefaultFirebaseOptionsDev.currentPlatform,
  );

  await NotificationService.initialize();

  runApp(
    const ProviderScope(
      child: PathikApp(),
    ),
  );
}

class PathikApp extends StatelessWidget {
  const PathikApp({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppConfig.instance;
    return MaterialApp.router(
      title: config.appName,
      debugShowCheckedModeBanner: config.showDebugBanner,
      theme: AppTheme.light,
      routerConfig: appRouter,
      builder: (context, child) => Banner(
        message: 'DEV',
        location: BannerLocation.topEnd,
        color: Colors.green,
        child: child!,
      ),
    );
  }
}
