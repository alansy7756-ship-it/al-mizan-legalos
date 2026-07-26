import '../../../../shared/widgets/common/app_home_button.dart';
import 'package:flutter/material.dart';
import '../../../../shared/widgets/common/app_back_button.dart';

class SubscriptionsScreen extends StatelessWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: const Text('الاشتراكات')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.subscriptions, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('قيد الإنشاء', style: TextStyle(fontSize: 18, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}


