import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/network/http_client.dart';

class ExportDialog extends StatelessWidget {
  final String title;
  final String exportPath;

  const ExportDialog({
    super.key,
    required this.title,
    required this.exportPath,
  });

  static void show({
    required BuildContext context,
    required String title,
    required String exportPath,
  }) {
    showDialog(
      context: context,
      builder: (_) => ExportDialog(title: title, exportPath: exportPath),
    );
  }

  Future<void> _download(BuildContext context, String format) async {
    Navigator.pop(context);
    final scaffold = ScaffoldMessenger.of(context);

    try {
      final queryParams = <String, String>{'type': format};
      final response = await HttpClient().downloadFile(
        exportPath,
        queryParams: queryParams,
      );

      final bytes = response.bodyBytes;
      final fileName = exportPath.replaceAll('/', '_').replaceAll('\\', '_');
      final dir = Directory.systemTemp;
      final file = File('${dir.path}${Platform.pathSeparator}$fileName.$format');
      await file.writeAsBytes(bytes);

      scaffold.showSnackBar(SnackBar(
        content: Text('تم حفظ الملف: ${file.path}'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'فتح',
          textColor: Colors.white,
          onPressed: () => Process.run('explorer', ['/select,${file.path}']),
        ),
      ));
    } on HttpException catch (e) {
      scaffold.showSnackBar(SnackBar(
        content: Text('خطأ: ${e.message}'),
        backgroundColor: Colors.red,
      ));
    } catch (e) {
      scaffold.showSnackBar(SnackBar(
        content: Text('فشل التحميل: $e'),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ExportOption(
            icon: Icons.table_chart,
            label: 'Excel (.xlsx)',
            color: const Color(0xFF217346),
            onTap: () => _download(context, 'xlsx'),
          ),
          const SizedBox(height: 12),
          _ExportOption(
            icon: Icons.description,
            label: 'CSV (.csv)',
            color: const Color(0xFF1A2A4A),
            onTap: () => _download(context, 'csv'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
      ],
    );
  }
}

class _ExportOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ExportOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: color.withAlpha(50)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 16),
            Text(label, style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
