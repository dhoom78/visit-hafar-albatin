import 'package:flutter_test/flutter_test.dart';

import 'package:visit_hafar_albatin_1/app.dart';
import 'package:visit_hafar_albatin_1/core/app_language.dart';
import 'package:visit_hafar_albatin_1/core/app_strings.dart';
import 'package:visit_hafar_albatin_1/core/firebase_bootstrap.dart';

void main() {
  testWidgets('shows firebase setup screen when backend is not configured', (
    tester,
  ) async {
    final strings = AppStrings.of(AppLanguage.ar);

    await tester.pumpWidget(
      const HafarGuideApp(
        bootstrapResult: FirebaseBootstrapResult.failure('Missing config'),
      ),
    );

    expect(find.byType(HafarGuideApp), findsOneWidget);
    expect(find.text(strings.setupTitle), findsOneWidget);
    expect(find.text(strings.retryLabel), findsOneWidget);
  });
}
