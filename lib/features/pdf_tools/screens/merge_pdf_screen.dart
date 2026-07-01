import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/models/document.dart';
import '../../documents/providers/document_provider.dart';
import '../services/pdf_tools_service.dart';

/// Screen for merging multiple PDF files.
class MergePdfScreen extends ConsumerStatefulWidget {
  const MergePdfScreen({super.key});

  @override
  ConsumerState<MergePdfScreen> createState() => _MergePdfScreenState();
}

class _MergePdfScreenState extends ConsumerState<MergePdfScreen> {
  final Set<String> _selectedFiles = {};
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final documents = ref.watch(documentProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Merge PDFs'),
        actions: [
          if (_selectedFiles.length >= 2)
            TextButton(
              onPressed: _isProcessing ? null : _mergeFiles,
              child: _isProcessing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('Merge (${_selectedFiles.length})'),
            ),
        ],
      ),
      body: documents.isEmpty
          ? const Center(
              child: Text('No documents available to merge.'),
            )
          : Column(
              children: [
                // Info banner
                if (_selectedFiles.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    color: colorScheme.primaryContainer.withOpacity(0.3),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            color: colorScheme.primary, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Select 2 or more documents to merge them into one PDF.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Document list
                Expanded(
                  child: ListView.separated(
                    itemCount: documents.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, indent: 56),
                    itemBuilder: (context, index) {
                      final doc = documents[index];
                      final isSelected = _selectedFiles.contains(doc.id);
                      return CheckboxListTile(
                        value: isSelected,
                        onChanged: (value) {
                          setState(() {
                            if (isSelected) {
                              _selectedFiles.remove(doc.id);
                            } else {
                              _selectedFiles.add(doc.id);
                            }
                          });
                        },
                        secondary: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.picture_as_pdf_rounded,
                            color: colorScheme.error,
                          ),
                        ),
                        title: Text(
                          doc.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${doc.pageCount} page${doc.pageCount == 1 ? '' : 's'} · ${doc.fileSizeFormatted}',
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
      bottomNavigationBar: _selectedFiles.isNotEmpty
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _selectedFiles.clear()),
                        child: const Text('Clear Selection'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: FilledButton(
                        onPressed: _selectedFiles.length >= 2
                            ? _mergeFiles
                            : null,
                        child: Text('Merge ${_selectedFiles.length} Files'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Future<void> _mergeFiles() async {
    setState(() => _isProcessing = true);

    try {
      final documents = ref.read(documentProvider);
      final selectedDocs = documents
          .where((doc) => _selectedFiles.contains(doc.id))
          .toList();

      final filePaths = selectedDocs.map((doc) => doc.filePath).toList();
      final outputName = PdfToolsService.generateFileName('merged');

      final result = await PdfToolsService.mergePdfs(
        filePaths: filePaths,
        outputName: outputName,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Merged ${filePaths.length} files successfully')),
        );
        context.pop(result);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => _isProcessing = false);
    }
  }
}
