import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:clone_app/screens/expenses/expense_claims_screen.dart';
import 'package:clone_app/screens/onboarding/onboarding_screen.dart';
import 'package:clone_app/services/auth_service.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Scenario 1: Default AuthService Role State', () {
    test('Unauthenticated session defaults to Employee without admin rights',
        () {
      AuthService().logout();
      expect(AuthService().role, 'Employee');
      expect(AuthService().isAdmin, isFalse);
      expect(AuthService().canReviewApprovals, isFalse);
    });
  });

  group('Scenario 2: Expense Claims UI (Mobile & Desktop)', () {
    testWidgets('Renders ExpenseClaimsScreen cleanly on mobile (390x844)',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ExpenseClaimsScreen())),
      );
      await tester.pump();

      expect(find.text('Expense Claims'), findsOneWidget);
      expect(find.text('New Claim'), findsOneWidget);
    });

    testWidgets('Renders ExpenseClaimsScreen cleanly on desktop (1280x800)',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ExpenseClaimsScreen())),
      );
      await tester.pump();

      expect(find.text('Expense Claims'), findsOneWidget);
      expect(find.text('New Claim'), findsOneWidget);
    });
  });

  group('Scenario 3: Onboarding & Offboarding UI (Mobile & Desktop)', () {
    testWidgets('Renders OnboardingScreen cleanly on mobile (390x844)',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: OnboardingScreen())),
      );
      await tester.pump();

      expect(find.text('Onboarding & Offboarding'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
    });

    testWidgets('Renders OnboardingScreen cleanly on desktop (1280x800)',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: OnboardingScreen())),
      );
      await tester.pump();

      expect(find.text('Onboarding & Offboarding'), findsOneWidget);
      expect(find.text('All'), findsOneWidget);
    });
  });
}
