import 'package:material_ui/material_ui.dart';

/// The Apna Dukaan brand badge (round, with the name and tagline), from `assets/brand/logo.png`.
/// Not the launcher icon, which stays as it is (`assets/icon/`).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/brand/logo.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    semanticLabel: 'Apna Dukaan',
  );
}
