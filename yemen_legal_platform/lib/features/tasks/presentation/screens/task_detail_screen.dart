import '../../../../shared/widgets/common/app_home_button.dart';
import 'package:flutter/material.dart';
import '../../../../shared/widgets/common/app_back_button.dart';

class TaskDetailScreen extends StatelessWidget {
  final int taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), actions: [const AppHomeButton()], title: Text('المهمة #$taskId')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.task_alt, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text('المهمة #$taskId', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            const Text('قيد الإنشاء', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}


