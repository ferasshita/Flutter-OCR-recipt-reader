import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/providers.dart';
import '../../../core/navigation/route_arguments.dart';
import '../../../generated/l10n/app_localizations.dart';

class ScanReceiptScreen extends ConsumerStatefulWidget {
  const ScanReceiptScreen({super.key});

  @override
  ConsumerState<ScanReceiptScreen> createState() => _ScanReceiptScreenState();
}

class _ScanReceiptScreenState extends ConsumerState<ScanReceiptScreen> {
  bool _processing = false;
  String? _error;

  Future<void> _pick(ImageSource source) async {
    setState(() {
      _processing = true;
      _error = null;
    });
    final l10n = AppLocalizations.of(context);
    File? savedFile;
    var pendingSaved = false;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source, imageQuality: 92);
      if (picked == null || !mounted) return;
      savedFile = await persistReceiptImage(File(picked.path));
      final connected = await hasNetwork(ref.read(connectivityProvider));
      if (!connected) {
        final id = await ref.read(expenseRepositoryProvider).savePendingReceipt(
          receiptImagePath: savedFile.path,
        );
        pendingSaved = true;
        if (mounted) {
          context.push(
            '/review',
            extra: ReviewArguments(draftId: id, imagePath: savedFile.path),
          );
        }
        return;
      }
      final currency = await ref.read(currentCurrencyProvider.future);
      final parsed = await ref.read(receiptExtractorProvider).extract(
        savedFile,
        currentDate: DateTime.now(),
        defaultCurrency: currency,
      );
      if (mounted) {
        context.push(
          '/review',
          extra: ReviewArguments(parsed: parsed, imagePath: savedFile.path),
        );
      }
    } on Object {
      if (!mounted) return;
      if (savedFile == null) {
        setState(() => _error = l10n.error);
        return;
      }
      if (!pendingSaved) {
        try {
          final id = await ref
              .read(expenseRepositoryProvider)
              .savePendingReceipt(receiptImagePath: savedFile.path);
          pendingSaved = true;
          if (mounted) {
            setState(() => _error = l10n.aiUnavailable);
            context.push(
              '/review',
              extra: ReviewArguments(draftId: id, imagePath: savedFile.path),
            );
          }
        } on Object {
          if (mounted) setState(() => _error = l10n.error);
        }
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scanReceipt)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _processing
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 20),
                    Text(l10n.processingReceipt),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.document_scanner_outlined,
                      size: 76,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(l10n.scanHint, textAlign: TextAlign.center),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _pick(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: Text(l10n.camera),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _pick(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(l10n.gallery),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
