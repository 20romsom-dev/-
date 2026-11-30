import 'package:flutter/material.dart';
import '../models/audio_models.dart';
import '../services/library_service.dart';
import '../theme/app_theme.dart';

Future<void> showImportUrlSheet(
  BuildContext context, {
  required LibraryService library,
  required AudioFolder folder,
}) async {
  final urlController = TextEditingController();
  final titleController = TextEditingController();
  bool downloadOffline = true;
  bool isBusy = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surfaceDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          return Padding(
            padding: EdgeInsets.only(
              right: 20,
              left: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'إضافة رابط أونلاين إلى "${folder.name}"',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'يدعم رابط صوت مباشر (.mp3) أو ملف مضغوط (.zip) يُفك تلقائياً أوفلاين أو قائمة تشغيل (.json).',
                    style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: urlController,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'الرابط (URL)',
                      hintText: 'https://example.com/pack.zip أو track.mp3',
                      prefixIcon: Icon(Icons.link_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'اسم المقطع (اختياري لروابط MP3)',
                      hintText: 'مثال: مولاي إني ببابك',
                      prefixIcon: Icon(Icons.title_rounded),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    value: downloadOffline,
                    activeThumbColor: AppTheme.amberPrimary,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'حفظ تلقائي أوفلاين على الهاتف',
                      style: TextStyle(fontSize: 14),
                    ),
                    onChanged: (v) => setState(() => downloadOffline = v),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.amberPrimary,
                      foregroundColor: AppTheme.bgMidnight,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: isBusy
                        ? null
                        : () async {
                            if (urlController.text.trim().isEmpty) return;
                            setState(() => isBusy = true);
                            final msg = await library.importFromUrl(
                              url: urlController.text,
                              targetFolderId: folder.id,
                              customTitle: titleController.text,
                              downloadImmediately: downloadOffline,
                            );
                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(msg)),
                              );
                            }
                          },
                    icon: isBusy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTheme.bgMidnight,
                            ),
                          )
                        : const Icon(Icons.cloud_download_rounded),
                    label: Text(
                      isBusy ? 'جاري التحميل والمعالجة...' : 'إضافة وتحميل',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
