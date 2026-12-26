import 'package:codelens/core/network/api_exception.dart';
import 'package:codelens/core/providers.dart';
import 'package:codelens/core/theme/app_theme.dart';
import 'package:codelens/core/widgets/state_views.dart';
import 'package:codelens/features/onboarding/presentation/onboarding_screen.dart';
import 'package:codelens/features/repositories/presentation/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

void main() {
  testWidgets('onboarding has three slides with Next', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const OnboardingScreen(),
        ),
      ),
    );

    expect(find.text('Discover great code'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Follow developers'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Show off your work'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });

  testWidgets('search waits for the user to stop typing', (tester) async {
    final github = FakeGitHub();
    final api = await github.api();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [githubApiProvider.overrideWithValue(api)],
        child: MaterialApp(theme: AppTheme.light, home: const SearchScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField), 'fl');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField), 'flutter');
    await tester.pump(const Duration(milliseconds: 300));
    expect(github.calls, 0);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(github.calls, 1);
    expect(github.paths.single.queryParameters['q'], 'flutter');
    expect(find.text('found'), findsOneWidget);
  });

  testWidgets('offline error view offers retry', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(
            error: const ApiException(ApiErrorType.offline, 'No internet'),
            onRetry: () => retried = true,
          ),
        ),
      ),
    );
    expect(find.text('You are offline'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });
}
