import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/config/router/route_names.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/document_card.dart';
import '../../documents/providers/document_provider.dart';

/// Search screen with debounce, recent searches, and live results.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _box = Hive.box('search_recent');
  Timer? _debounce;
  String _query = '';
  List<String> _recentSearches = [];
  bool _showRecent = true;

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _loadRecentSearches() {
    final stored = _box.get('recent_searches', defaultValue: <String>[]);
    _recentSearches = List<String>.from(stored);
  }

  void _persistRecentSearches() {
    _box.put('recent_searches', _recentSearches);
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      setState(() {
        _query = value;
        _showRecent = value.isEmpty;
      });
      if (value.isNotEmpty) {
        _saveRecentSearch(value);
      }
    });
  }

  void _saveRecentSearch(String query) {
    if (!_recentSearches.contains(query)) {
      _recentSearches.insert(0, query);
      if (_recentSearches.length > 10) {
        _recentSearches = _recentSearches.sublist(0, 10);
      }
      _persistRecentSearches();
    }
  }

  void _onSearchSubmitted(String value) {
    if (value.isNotEmpty) {
      _saveRecentSearch(value);
      setState(() {
        _query = value;
        _showRecent = false;
      });
    }
  }

  void _clearRecentSearches() {
    setState(() => _recentSearches.clear());
    _persistRecentSearches();
  }

  void _removeRecentSearch(String search) {
    setState(() => _recentSearches.remove(search));
    _persistRecentSearches();
  }

  @override
  Widget build(BuildContext context) {
    final documents = ref.watch(documentProvider);
    final colorScheme = Theme.of(context).colorScheme;

    final results = _query.isEmpty
        ? <dynamic>[]
        : documents
            .where((doc) =>
                doc.title.toLowerCase().contains(_query.toLowerCase()))
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          focusNode: _focusNode,
          decoration: InputDecoration(
            hintText: 'Search documents...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          onChanged: _onSearchChanged,
          onSubmitted: _onSearchSubmitted,
          textInputAction: TextInputAction.search,
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_rounded),
              onPressed: () {
                _controller.clear();
                setState(() {
                  _query = '';
                  _showRecent = true;
                });
              },
            ),
        ],
      ),
      body: _showRecent && _query.isEmpty
          ? _buildRecentSearches(colorScheme)
          : _buildSearchResults(results, colorScheme),
    );
  }

  Widget _buildRecentSearches(ColorScheme colorScheme) {
    if (_recentSearches.isEmpty) {
      return const EmptyState(
        icon: Icons.history_rounded,
        title: 'No Recent Searches',
        description: 'Your recent searches will appear here.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Searches',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              TextButton(
                onPressed: _clearRecentSearches,
                child: const Text('Clear All'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: _recentSearches.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 56),
            itemBuilder: (context, index) {
              final search = _recentSearches[index];
              return ListTile(
                leading: const Icon(Icons.history_rounded),
                title: Text(search),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => _removeRecentSearch(search),
                ),
                onTap: () {
                  _controller.text = search;
                  _onSearchChanged(search);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults(List results, ColorScheme colorScheme) {
    if (_query.isEmpty) {
      return const EmptyState(
        icon: Icons.search_rounded,
        title: 'Search Your Documents',
        description: 'Type a document name to find it instantly.',
      );
    }

    if (results.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_rounded,
        title: 'No Results Found',
        description: 'No documents match "$_query"',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Text(
            '${results.length} result${results.length == 1 ? '' : 's'}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: results.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 56),
            itemBuilder: (context, index) {
              final doc = results[index];
              return DocumentCard(
                title: doc.title,
                subtitle:
                    '${doc.pageCount} page${doc.pageCount == 1 ? '' : 's'}',
                fileSize: doc.fileSizeFormatted,
                isFavorite: doc.favorite,
                onTap: () {
                  context.push(
                    '${RouteNames.viewer}?path=${Uri.encodeComponent(doc.filePath)}&title=${Uri.encodeComponent(doc.title)}',
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
