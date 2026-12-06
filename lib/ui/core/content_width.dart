import 'package:material_ui/material_ui.dart';

class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, this.maxWidth = 600, required this.child});

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
