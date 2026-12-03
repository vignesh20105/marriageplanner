import 'package:flutter/material.dart';

/// Wraps modal dialog content so popups stretch cleanly on phone screens
/// while capping width on tablets.
class WideDialogContent extends StatelessWidget {
  const WideDialogContent({
    super.key,
    required this.child,
    this.maxWidth = 520,
  });

  final Widget child;
  final double maxWidth;

  static const EdgeInsets defaultInsetPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 24,
  );

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(width: double.maxFinite, child: child),
    );
  }
}
