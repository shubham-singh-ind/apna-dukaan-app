import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  runApp(
    // No automatic retries: screens show their own "Try again" buttons.
    ProviderScope(retry: (_, _) => null, child: const ApnaDukaanApp()),
  );
}
