import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:findit/app.dart';
import 'package:findit/domain/entities/item.dart';
import 'package:findit/data/repositories/item_repository.dart';
import 'package:findit/presentation/providers/item_provider.dart';

void main() {
  testWidgets('App renders home page', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemRepositoryProvider.overrideWithValue(_TestRepository()),
        ],
        child: const FindItApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('FindIt'), findsOneWidget);
  });
}

class _TestRepository implements IItemRepository {
  @override
  Stream<List<Item>> watchAllItems() => Stream.value([]);

  @override
  Future<List<Item>> getAllItems() async => [];

  @override
  Future<Item?> getItemById(String id) async => null;

  @override
  Future<void> addItem(Item item) async {}

  @override
  Future<void> updateItem(Item item) async {}

  @override
  Future<void> deleteItem(String id) async {}

  @override
  Future<List<Item>> searchItems(String query) async => [];

  @override
  Future<List<String>> getAllTags() async => [];

  @override
  Future<List<Item>> getItemsByTag(String tag) async => [];
}
