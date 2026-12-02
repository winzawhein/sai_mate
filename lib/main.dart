import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';

// Preserve the public app entry points for integrations.
export 'app.dart';
export 'presentation/shell/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://wvpdnbncweoebtnnsrag.supabase.co',
  );
  const key = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_SLBMcNyMVCtJgMvker0bbQ_tygR6cWj',
  );
  await Supabase.initialize(url: url, publishableKey: key);
  runApp(const ProviderScope(child: SaiMateApp()));
}
