import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_spacing.dart';
import '../services/pdf_tools_service.dart';

/// Screen for splitting a PDF into separate files.
class SplitPdfScreen extends ConsumerStatefulWidget {
  const SplitPdfScreen({super.key, required this.filePath});

  final String filePath;

  @override
  ConsumerState<SplitPdfScreen> createState() => _SplitPdfScreenState();
}

class _SplitPdfScreenState extends ConsumerState<SplitPdfScreen> {
  int _totalPages = 0;
  final Set<int> _selectedPages = {};
  String _splitMode = 'individual'; // 'individual' or 'range'
  int _rangeStart = 1;
  int _rangeEnd = 1;
  bool _isProcessing = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPageCount();
  }

  Future<void> _loadPageCount() async {
    final count = await PdfToolsService.getPageCount(widget.filePath);
    if (mounted) {
      setState(() {
        _totalPages = count;
        _rangeEnd = count;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Split PDF'),
        actions: [
          TextButton(
            onPressed: _isProcessing || !_canSplit ? null : _splitFile,
            child: _isProcessing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Split'),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Split mode selector
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'individual',
                  label: Text('Select Pages'),
                  icon: Icon(Icons.select_all_rounded),
                ),
                ButtonSegment(
                  value: 'range',
                  label: Text('Page Range'),
                  icon: Icon(Icons.horizontal_rule_rounded),
                ),
              ],
              selected: {_splitMode},
              onSelectionChanged: (modes) {
                setState(() => _splitMode = modes.first);
              },
            ),
          ),

          // Page count info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
            child: Text(
              'Total Pages: $_totalPages',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),

          // Content based on mode
          Expanded(
            child: _splitMode == 'individual'
                ? _buildPageSelection(colorScheme)
                : _buildRangeSelection(colorScheme),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_splitMode == 'individual')
                Text(
                  '${_selectedPages.length} page${_selectedPages.length == 1 ? '' : 's'} selected',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _canSplit ? _splitFile : null,
                  child: const Text('Split PDF'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _canSplit {
    if (_isProcessing) return false;
    if (_splitMode == 'individual') return _selectedPages.isNotEmpty;
    return _rangeStart <= _rangeEnd && _rangeEnd <= _totalPages;
  }

  Widget _buildPageSelection(ColorScheme colorScheme) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.75,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
      ),
      itemCount: _totalPages,
      itemBuilder: (context, index) {
        final pageNumber = index + 1;
        final isSelected = _selectedPages.contains(pageNumber);

        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                _selectedPages.remove(pageNumber);
              } else {
                _selectedPages.add(pageNumber);
              }
            });
          },
          child: Card(
            color: isSelected ? colorScheme.primaryContainer : null,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.description_rounded,
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$pageNumber',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isSelected ? colorScheme.primary : null,
                      ),
                    ),
                  ],
                ),
                if (isSelected)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: colorScheme.primary,
                      size: 18,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRangeSelection(ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Start Page',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            TextFormField(
                              initialValue: '$_rangeStart',
                              keyboardType: TextInputType.number,
                              onChanged: (value) {
                                setState(() {
                                  _rangeStart = int.tryParse(value) ?? 1;
                                });
                              },
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'End Page',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            TextFormField(
                              initialValue: '$_rangeEnd',
                              keyboardType: TextInputType.number,
                              onChanged: (value) {
                                setState(() {
                                  _rangeEnd = int.tryParse(value) ?? _totalPages;
                                });
                              },
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  // Quick range buttons
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _rangeStart = 1;
                          _rangeEnd = (_totalPages / 2).ceil();
                        }),
                        child: const Text('First Half'),
                      ),
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _rangeStart = (_totalPages / 2).ceil() + 1;
                          _rangeEnd = _totalPages;
                        }),
                        child: const Text('Second Half'),
                      ),
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _rangeStart = 1;
                          _rangeEnd = _totalPages;
                        }),
                        child: const Text('All Pages'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Preview
          Text(
            'Will extract pages $_rangeStart to $_rangeEnd '
            '(${_rangeEnd - _rangeStart + 1} pages)',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.primary,
                ),
          ),
        ],
      ),
    );
  }

  Future<void> _splitFile() async {
    setState(() => _isProcessing = true);

    try {
      final outputName = PdfToolsService.generateFileName('split');

      if (_splitMode == 'individual') {
        await PdfToolsService.splitPdf(
          filePath: widget.filePath,
          pageNumbers: _selectedPages.toList()..sort(),
          outputPrefix: outputName,
        );
      } else {
        await PdfToolsService.splitPdfRange(
          filePath: widget.filePath,
          startPage: _rangeStart,
          endPage: _rangeEnd,
          outputName: outputName,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF split successfully')),
        );
        context.pop();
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
