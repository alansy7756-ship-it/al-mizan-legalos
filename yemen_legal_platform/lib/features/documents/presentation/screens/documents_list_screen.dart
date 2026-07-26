import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/common/app_back_button.dart';
import '../../../../shared/widgets/common/app_home_button.dart';
import '../../../../shared/widgets/common/error_display.dart';
import '../../../../shared/widgets/common/loading_widget.dart';
import '../../../../shared/widgets/common/glass_card.dart';
import '../../../../shared/widgets/common/empty_state.dart';
import '../../../../core/theme/app_animations.dart';
import '../../../../core/services/ocr_service.dart';
import '../../data/models/document_models.dart';
import '../providers/documents_provider.dart';
import 'document_view_screen.dart';

class DocumentsListScreen extends StatefulWidget {
  final int? caseId;
  final int? clientId;
  const DocumentsListScreen({super.key, this.caseId, this.clientId});

  @override
  State<DocumentsListScreen> createState() => _DocumentsListScreenState();
}

class _DocumentsListScreenState extends State<DocumentsListScreen> {
  final OcrService _ocrService = OcrService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DocumentsProvider>().fetchDocuments(caseId: widget.caseId, clientId: widget.clientId);
    });
  }

  Future<void> _downloadDocument(Document doc) async {
    final ext = (doc.file?.split('.').last ?? 'pdf').replaceAll(RegExp(r'[^\w.]'), '');
    final savePath = '${Directory.systemTemp.path}/${doc.id}_doc.$ext';
    final provider = context.read<DocumentsProvider>();
    final file = await provider.downloadDocument(doc, savePath);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(file != null ? 'تم التحميل: ${file.path}' : 'فشل التحميل'),
      ));
    }
  }

  Future<void> _scanDocument() async {
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مسح مستند ضوئي'),
        content: const Text('اختر مصدر الصورة:'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(ctx, ImageSource.camera),
            icon: const Icon(Icons.camera_alt_rounded),
            label: const Text('الكاميرا'),
          ),
          TextButton.icon(
            onPressed: () => Navigator.pop(ctx, ImageSource.gallery),
            icon: const Icon(Icons.photo_library_rounded),
            label: const Text('المعرض'),
          ),
        ],
      ),
    );
    if (source == null || !context.mounted) return;

    final xfile = await _ocrService.pickImage(useCamera: source == ImageSource.camera);
    if (xfile == null || !context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final result = await _ocrService.processImage(xfile);

    if (!context.mounted) return;
    Navigator.pop(context);

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result.error ?? 'فشلت عملية المسح'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    if (!context.mounted) return;
    _showOcrResult(result);
  }

  void _showOcrResult(OcrResult result) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('نص المستند الممسوح'),
        content: SingleChildScrollView(
          child: Text(
            result.text ?? (result.warning ?? 'لم يتم العثور على نصوص'),
            textDirection: TextDirection.rtl,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          if (result.text != null && result.text!.isNotEmpty)
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _saveOcrText(result.text!);
              },
              icon: const Icon(Icons.save_rounded),
              label: const Text('حفظ النص كمستند'),
            ),
        ],
      ),
    );
  }

  Future<void> _saveOcrText(String text) async {
    final provider = context.read<DocumentsProvider>();
    final doc = Document(
      id: 0,
      title: 'نص ممسوح ضوئياً - ${DateTime.now().toString().substring(0, 16)}',
      notes: text,
      fileType: 'ocr_text',
      createdAt: DateTime.now(),
    );
    final ok = await provider.createDocument(doc, caseId: widget.caseId, clientId: widget.clientId);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? 'تم حفظ النص بنجاح' : 'فشل حفظ النص'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(context.l10n.documentsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.document_scanner_rounded),
            tooltip: 'مسح مستند ضوئي',
            onPressed: _scanDocument,
          ),
          const AppHomeButton(),
        ],
      ),
      body: Consumer<DocumentsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.documents.isEmpty) return const LoadingWidget();
          if (provider.error != null && provider.documents.isEmpty) return ErrorDisplay(message: provider.error!, onRetry: () => provider.fetchDocuments(caseId: widget.caseId, clientId: widget.clientId));
          if (provider.documents.isEmpty) return const EmptyState(
            icon: Icons.description_outlined,
            title: 'لا توجد مستندات',
          );

          return RefreshIndicator(
            onRefresh: () => provider.fetchDocuments(caseId: widget.caseId, clientId: widget.clientId),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.documents.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final doc = provider.documents[index];
                return FadeIn(
                  delayMs: index * 50,
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    onTap: doc.file != null ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => DocumentViewScreen(documentId: doc.id))) : null,
                    child: ListTile(
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: doc.fileIcon == Icons.picture_as_pdf_rounded ? Colors.red.withAlpha(20) : Colors.blue.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(doc.fileIcon, color: doc.fileIcon == Icons.picture_as_pdf_rounded ? Colors.red : Colors.blue, size: 28),
                      ),
                      title: Text(doc.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(doc.uploadedBy, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                          Text(doc.createdAt.toString().substring(0, 10), style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                        ],
                      ),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(icon: const Icon(Icons.download_rounded, color: Colors.blue), onPressed: () => _downloadDocument(doc)),
                        IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Colors.red), onPressed: () async {
                          final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                            title: const Text('حذف المستند'),
                            content: const Text('هل أنت متأكد من حذف هذا المستند؟'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
                              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف')),
                            ],
                          ));
                          if (ok == true && context.mounted) {
                            await context.read<DocumentsProvider>().deleteDocument(doc.id);
                          }
                        }),
                      ]),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
