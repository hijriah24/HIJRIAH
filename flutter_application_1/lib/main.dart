import 'package:material_ui/material_ui.dart';

import 'screens/store_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const HijriahGoldHouseApp());
}

class HijriahGoldHouseApp extends StatelessWidget {
  const HijriahGoldHouseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hijriah Gold House',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const StoreShell(),
    );
  }
}
