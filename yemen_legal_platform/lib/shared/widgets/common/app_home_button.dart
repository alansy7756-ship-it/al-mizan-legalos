import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

class AppHomeButton extends StatelessWidget {
  final Color? color;

  const AppHomeButton({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.home_rounded, color: color, size: 22),
      tooltip: 'الرئيسية',
      onPressed: () {
        final role = context.read<AuthProvider>().user?['role'] as String?;
        final route = switch (role) {
          'engineer' => '/engineer',
          'lead_lawyer' => '/lead-lawyer',
          'trainee' => '/trainee',
          'client' => '/client',
          _ => '/',
        };
        context.go(route);
      },
    );
  }
}
