import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mpenzi_hazina/core/api.dart';
import 'package:mpenzi_hazina/main.dart';

class _FakeApi extends Api {
  @override
  Future<void> requestCode(String email) async {}
}

void main() {
  testWidgets('mobile sign-in keeps the logo and removes the artwork panel',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(api: Api(), complete: () {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.image(const AssetImage('assets/brand/logo-full-transparent.png')),
      findsOneWidget,
    );
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Keep every gift\nin view.'), findsNothing);
    expect(find.text('Sign in or get started'), findsOneWidget);
    expect(find.text('Send sign-in code'), findsOneWidget);
    expect(find.text('No password needed.'), findsNothing);
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('desktop sign-in also uses the simplified layout',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() async => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(api: Api(), complete: () {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Every contribution,\ncounted with care.'), findsNothing);
    expect(find.text('Send sign-in code'), findsOneWidget);
  });

  testWidgets('sign-in code request switches to verification', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(api: _FakeApi(), complete: () {}),
      ),
    );
    await tester.enterText(find.byType(TextField), 'test@example.com');
    await tester.tap(find.text('Send sign-in code'));
    await tester.pumpAndSettle();

    expect(find.text('Check your inbox'), findsOneWidget);
    expect(find.text('Verify and continue'), findsOneWidget);
    expect(find.text('No password needed.'), findsNothing);
  });
}
