import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/transaction.dart';
import 'models/loan.dart';
import 'providers/transaction_provider.dart';
import 'providers/loan_provider.dart';
import 'providers/settings_provider.dart';
import 'router/app_router.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── System UI ───────────────────────────────────────
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.surfaceContainer,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── Hive ────────────────────────────────────────────
  await Hive.initFlutter();
  Hive.registerAdapter(TransactionTypeAdapter());
  Hive.registerAdapter(TransactionCategoryAdapter());
  Hive.registerAdapter(TransactionAdapter());
  Hive.registerAdapter(LoanTypeAdapter());
  Hive.registerAdapter(LoanAdapter());

  await Hive.openBox<Transaction>('transactions');
  await Hive.openBox<Loan>('loans');
  await Hive.openBox('settings');

  // ── Notifications ───────────────────────────────────
  await NotificationService().initialize();

  runApp(const PesaSmartApp());
}

class PesaSmartApp extends StatelessWidget {
  const PesaSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TransactionProvider()..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => LoanProvider()..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider()..init(),
        ),
      ],
      child: MaterialApp.router(
        title: 'PesaSmart',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: appRouter,
      ),
    );
  }
}
