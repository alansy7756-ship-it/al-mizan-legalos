import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppBackButton extends StatelessWidget {
  final String? fallbackRoute;
  final Color? color;
  final VoidCallback? onPressed;

  const AppBackButton({
    super.key,
    this.fallbackRoute,
    this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return IconButton(
      icon: Icon(
        isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_rounded,
        color: color,
        size: 20,
      ),
      onPressed: onPressed ?? () {
        if (context.canPop()) {
          context.pop();
        } else if (fallbackRoute != null) {
          context.go(fallbackRoute!);
        }
      },
    );
  }
}
