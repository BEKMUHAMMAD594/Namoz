import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppTheme { light, dark, system }

// Provider-и оддӣ барои нигоҳдории bool (true — dark mode, false — light mode)
final themeProvider = StateProvider<AppTheme>((ref) {
  return AppTheme.system; // system by default
});
