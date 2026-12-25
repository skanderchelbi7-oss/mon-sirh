import 'package:flutter/material.dart';

/// Centre le contenu et limite sa largeur sur grand écran (web, tablette).
class Centre extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const Centre({super.key, required this.child, this.maxWidth = 640});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
