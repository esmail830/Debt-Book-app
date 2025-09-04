import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/ui/home_page.dart';
import 'src/ui/theme.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'دفتر الديون',
      theme: AppTheme.lightTheme,
      home: const HomePage(),
      localizationsDelegates: const [
        // add localization delegates if needed
      ],
    );
  }
}
