// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_subscription_app/features/accounting/data/repositories/accounting_repository.dart';
import 'package:flutter_subscription_app/features/accounting/data/sources/local_data_source.dart';
import 'package:flutter_subscription_app/main.dart';

void main() {
  testWidgets('MyApp loads with repository', (WidgetTester tester) async {
    final localDataSource = LocalDataSource();
    final repository = AccountingRepository(localDataSource);
    await tester.pumpWidget(MyApp(repository: repository));
    await tester.pumpAndSettle();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
