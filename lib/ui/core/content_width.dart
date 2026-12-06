import 'package:material_ui/material_ui.dart';

class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child});

  static const double maxWidth = 600;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
