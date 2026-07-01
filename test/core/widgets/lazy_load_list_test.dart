import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../lib/core/widgets/lazy_load_list.dart';

void main() {
  group('LazyLoadList', () {
    testWidgets('should display items up to initialLoadCount', (
      WidgetTester tester,
    ) async {
      final items = List.generate(50, (i) => 'Item $i');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LazyLoadList<String>(
              items: items,
              initialLoadCount: 10,
              itemBuilder: (context, index, item) {
                return ListTile(title: Text(item));
              },
            ),
          ),
        ),
      );

      expect(find.text('Item 0'), findsOneWidget);
      expect(find.text('Item 9'), findsOneWidget);
      expect(find.text('Item 10'), findsNothing);
    });

    testWidgets('should show empty widget when items is empty', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LazyLoadList<String>(
              items: [],
              itemBuilder: (context, index, item) {
                return ListTile(title: Text(item));
              },
              emptyWidget: const Text('No items'),
            ),
          ),
        ),
      );

      expect(find.text('No items'), findsOneWidget);
    });

    testWidgets('should display all items when count is small enough', (
      WidgetTester tester,
    ) async {
      final items = List.generate(5, (i) => 'Item $i');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LazyLoadList<String>(
              items: items,
              initialLoadCount: 20,
              itemBuilder: (context, index, item) {
                return ListTile(title: Text(item));
              },
            ),
          ),
        ),
      );

      expect(find.text('Item 0'), findsOneWidget);
      expect(find.text('Item 4'), findsOneWidget);
    });

    testWidgets('should use separatorBuilder when provided', (
      WidgetTester tester,
    ) async {
      final items = List.generate(3, (i) => 'Item $i');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LazyLoadList<String>(
              items: items,
              initialLoadCount: 10,
              itemBuilder: (context, index, item) {
                return ListTile(title: Text(item));
              },
              separatorBuilder: (context, index) {
                return const Divider(height: 1);
              },
            ),
          ),
        ),
      );

      expect(find.byType(Divider), findsNWidgets(2));
    });
  });

  group('LazyLoadGrid', () {
    testWidgets('should display grid items', (WidgetTester tester) async {
      final items = List.generate(20, (i) => 'Item $i');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LazyLoadGrid<String>(
              items: items,
              initialLoadCount: 30,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
              ),
              itemBuilder: (context, index, item) {
                return Center(child: Text(item));
              },
            ),
          ),
        ),
      );

      expect(find.text('Item 0'), findsOneWidget);
      expect(find.text('Item 19'), findsOneWidget);
    });
  });
}
