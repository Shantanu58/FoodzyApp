import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repository.dart';
import 'screens/splash.dart';
import 'state/app_state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // TODO(backend): swap DemoRepository for an API-backed FoodRepository.
  runApp(ChangeNotifierProvider(create: (_) => AppState(DemoRepository()), child: const FoodzyApp()));
}

class FoodzyApp extends StatelessWidget {
  const FoodzyApp({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = context.select<AppState, bool>((s) => s.dark);
    return MaterialApp(
      title: 'Foodzy',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey,
      theme: buildTheme(false),
      darkTheme: buildTheme(true),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}
