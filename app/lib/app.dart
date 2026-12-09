import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/router.dart';
import 'theme/app_theme.dart';

class ArviHomeApp extends ConsumerWidget {
  const ArviHomeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Arvi Home',
      theme: buildAppTheme(),
      routerConfig: appRouter,
    );
  }
}
