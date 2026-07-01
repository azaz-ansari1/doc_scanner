import 'package:flutter/material.dart';

/// A list widget that lazy-loads items in batches for performance.
class LazyLoadList<T> extends StatefulWidget {
  const LazyLoadList({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.separatorBuilder,
    this.initialLoadCount = 20,
    this.loadMoreCount = 20,
    this.scrollDirection = Axis.vertical,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
    this.onLoadMore,
    this.emptyWidget,
  });

  final List<T> items;
  final Widget Function(BuildContext context, int index, T item) itemBuilder;
  final Widget Function(BuildContext context, int index)? separatorBuilder;
  final int initialLoadCount;
  final int loadMoreCount;
  final Axis scrollDirection;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final VoidCallback? onLoadMore;
  final Widget? emptyWidget;

  @override
  State<LazyLoadList<T>> createState() => _LazyLoadListState<T>();
}

class _LazyLoadListState<T> extends State<LazyLoadList<T>> {
  int _visibleCount = 0;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _visibleCount = widget.initialLoadCount.clamp(0, widget.items.length);
  }

  @override
  void didUpdateWidget(covariant LazyLoadList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      _visibleCount = _visibleCount.clamp(0, widget.items.length);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty && widget.emptyWidget != null) {
      return widget.emptyWidget!;
    }

    final displayCount = _visibleCount.clamp(0, widget.items.length);

    if (widget.scrollDirection == Axis.vertical) {
      return ListView.separated(
        scrollDirection: widget.scrollDirection,
        padding: widget.padding,
        physics: widget.physics,
        shrinkWrap: widget.shrinkWrap,
        itemCount: displayCount + (displayCount < widget.items.length ? 1 : 0),
        separatorBuilder: widget.separatorBuilder ??
            (_, __) => const SizedBox.shrink(),
        itemBuilder: (context, index) {
          if (index >= displayCount) {
            _loadMore();
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          return widget.itemBuilder(context, index, widget.items[index]);
        },
      );
    }

    return ListView.separated(
      scrollDirection: widget.scrollDirection,
      padding: widget.padding,
      physics: widget.physics,
      shrinkWrap: widget.shrinkWrap,
      itemCount: displayCount + (displayCount < widget.items.length ? 1 : 0),
      separatorBuilder: widget.separatorBuilder ??
          (_, __) => const SizedBox.shrink(),
      itemBuilder: (context, index) {
        if (index >= displayCount) {
          _loadMore();
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        return widget.itemBuilder(context, index, widget.items[index]);
      },
    );
  }

  void _loadMore() {
    if (_isLoadingMore) return;
    _isLoadingMore = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _visibleCount =
            (_visibleCount + widget.loadMoreCount).clamp(0, widget.items.length);
        _isLoadingMore = false;
      });
      widget.onLoadMore?.call();
    });
  }
}

/// A grid view with lazy loading support.
class LazyLoadGrid<T> extends StatefulWidget {
  const LazyLoadGrid({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.gridDelegate,
    this.initialLoadCount = 30,
    this.loadMoreCount = 30,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
  });

  final List<T> items;
  final Widget Function(BuildContext context, int index, T item) itemBuilder;
  final SliverGridDelegate gridDelegate;
  final int initialLoadCount;
  final int loadMoreCount;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;

  @override
  State<LazyLoadGrid<T>> createState() => _LazyLoadGridState<T>();
}

class _LazyLoadGridState<T> extends State<LazyLoadGrid<T>> {
  int _visibleCount = 0;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _visibleCount = widget.initialLoadCount.clamp(0, widget.items.length);
  }

  @override
  Widget build(BuildContext context) {
    final displayCount = _visibleCount.clamp(0, widget.items.length);

    return GridView.builder(
      padding: widget.padding,
      physics: widget.physics,
      shrinkWrap: widget.shrinkWrap,
      gridDelegate: widget.gridDelegate,
      itemCount: displayCount + (displayCount < widget.items.length ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= displayCount) {
          _loadMore();
          return const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        return widget.itemBuilder(context, index, widget.items[index]);
      },
    );
  }

  void _loadMore() {
    if (_isLoadingMore) return;
    _isLoadingMore = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _visibleCount =
            (_visibleCount + widget.loadMoreCount).clamp(0, widget.items.length);
        _isLoadingMore = false;
      });
    });
  }
}
