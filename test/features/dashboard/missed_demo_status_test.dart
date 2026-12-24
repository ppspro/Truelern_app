import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truelearn/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:truelearn/features/auth/domain/repositories/auth_repository.dart';
import 'package:truelearn/features/dashboard/presentation/screens/parent_dashboard_screen.dart';
import 'package:truelearn/features/dashboard/presentation/widgets/child_enrollment_status_card.dart';

class FakeDemoStatusAuthRepo extends Fake implements AuthRepository {
  FakeDemoStatusAuthRepo({this.statusResponse, this.demoResponse});

  Map<String, dynamic>? statusResponse;
  Map<String, dynamic>? demoResponse;

  @override
  Future<Map<String, dynamic>?> getParentStatus({String? studentId}) async =>
      statusResponse;

  @override
  Future<Map<String, dynamic>?> getParentDemo({String? studentId}) async =>
      demoResponse;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  test('past scheduled demo not marked completed resolves as missed/rebook', () async {
    final repo = FakeDemoStatusAuthRepo(
      statusResponse: {
        'state': 'STATE_3',
        'description': 'Demo scheduled',
        'action': 'join_demo',
      },
      demoResponse: {
        'demoId': 'd1',
        'demoCode': 'DEMO-5337275436',
        'status': 'scheduled',
        'scheduledStart':
            DateTime.now().subtract(const Duration(hours: 15)).toIso8601String(),
        'scheduledEnd':
            DateTime.now().subtract(const Duration(hours: 14)).toIso8601String(),
      },
    );

    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    final result = await container.read(
      parentChildStatusProvider('rowan-id').future,
    );
    expect(result?['state'], 'STATE_2');
    expect(result?['action'], 'rebook_demo');
    expect(result?['demoStatus'], 'missed');
  });

  test('explicitly completed demo resolves as waiting_review STATE_3', () async {
    final repo = FakeDemoStatusAuthRepo(
      statusResponse: {
        'state': 'STATE_3',
        'description': 'Demo scheduled',
        'action': 'join_demo',
      },
      demoResponse: {
        'demoId': 'd2',
        'status': 'completed',
        'scheduledStart':
            DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(),
        'scheduledEnd':
            DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
      },
    );

    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    final result = await container.read(
      parentChildStatusProvider('completed-child').future,
    );
    expect(result?['state'], 'STATE_3');
    expect(result?['demoStatus'], 'completed');
  });

  test('cancelled demo resolves as cancelled/rebook', () async {
    final repo = FakeDemoStatusAuthRepo(
      statusResponse: {
        'state': 'STATE_3',
        'description': 'Demo scheduled',
      },
      demoResponse: {
        'demoId': 'd3',
        'status': 'cancelled',
        'scheduledStart':
            DateTime.now().add(const Duration(hours: 2)).toIso8601String(),
        'scheduledEnd':
            DateTime.now().add(const Duration(hours: 3)).toIso8601String(),
      },
    );

    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    final result = await container.read(
      parentChildStatusProvider('cancelled-child').future,
    );
    expect(result?['state'], 'STATE_2');
    expect(result?['action'], 'rebook_demo');
    expect(result?['demoStatus'], 'cancelled');
  });

  test('future scheduled demo resolves as join_demo STATE_2', () async {
    final repo = FakeDemoStatusAuthRepo(
      statusResponse: {
        'state': 'STATE_3',
        'description': 'Demo scheduled',
        'action': 'join_demo',
      },
      demoResponse: {
        'demoId': 'd4',
        'status': 'scheduled',
        'scheduledStart':
            DateTime.now().add(const Duration(hours: 2)).toIso8601String(),
        'scheduledEnd':
            DateTime.now().add(const Duration(hours: 3)).toIso8601String(),
      },
    );

    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    final result = await container.read(
      parentChildStatusProvider('future-child').future,
    );
    expect(result?['state'], 'STATE_2');
    expect(result?['action'], 'join_demo');
    expect(result?['demoStatus'], 'scheduled');
  });

  testWidgets('ChildEnrollmentStatusCard shows missed demo rebook prompt', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChildEnrollmentStatusCard(
            stage: ChildPreEnrollmentStage.demoMissed,
            childFirstName: 'Rowan',
            onActionTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Demo Missed'), findsOneWidget);
    expect(find.text('Missed Demo — Book Again'), findsOneWidget);
    expect(
      find.textContaining('Rowan did not attend the scheduled demo session'),
      findsOneWidget,
    );
    expect(find.text('Rebook Demo Session'), findsOneWidget);
    expect(find.text('Awaiting Approval'), findsNothing);
    expect(find.textContaining('completed the demo session'), findsNothing);

    await tester.tap(find.text('Rebook Demo Session'));
    expect(tapped, isTrue);
  });
}
