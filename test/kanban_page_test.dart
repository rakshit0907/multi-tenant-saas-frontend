import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:saas_app/pages/kanban_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Map<String, dynamic>> sampleTasks() => [
  {'id': 't1', 'title': 'Write docs', 'status': 'PENDING', 'priority': 'LOW'},
  {
    'id': 't2',
    'title': 'Build login',
    'status': 'IN_PROGRESS',
    'priority': 'HIGH',
  },
  {
    'id': 't3',
    'title': 'Ship MVP',
    'status': 'COMPLETED',
    'priority': 'MEDIUM',
  },
];

/// A pretend backend that answers the requests the Kanban screen makes.
http.Client fakeServer({String role = 'OWNER', bool Function()? isUp}) {
  return MockClient((request) async {
    if (isUp != null && !isUp()) {
      return http.Response('server error', 500);
    }

    final path = request.url.path;

    if (path == '/projects/p1/my-role') {
      return http.Response(jsonEncode({'role': role}), 200);
    }

    if (path == '/tasks/project/p1') {
      return http.Response(jsonEncode(sampleTasks()), 200);
    }

    if (path == '/projects/p1/members' ||
        path == '/tasks/project/p1/labels' ||
        path == '/projects/p1/milestones') {
      return http.Response('[]', 200);
    }

    return http.Response('not found: $path', 404);
  });
}

Future<void> openKanban(WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(
      home: KanbanPage(projectId: 'p1', projectName: 'Test Project'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'token': 'test-token'});
  });

  testWidgets('puts tasks into the right tabs', (tester) async {
    await http.runWithClient(() async {
      await openKanban(tester);

      expect(find.text('Test Project'), findsOneWidget);
      expect(find.text('3 tasks'), findsOneWidget);
      expect(find.text('Pending (1)'), findsOneWidget);
      expect(find.text('In Progress (1)'), findsOneWidget);
      expect(find.text('Completed (1)'), findsOneWidget);
      expect(find.text('Write docs'), findsOneWidget);
    }, () => fakeServer());
  });

  testWidgets('an owner sees the create-task and labels buttons', (
    tester,
  ) async {
    await http.runWithClient(() async {
      await openKanban(tester);

      expect(find.byTooltip('Create task'), findsOneWidget);
      expect(find.byTooltip('Manage labels'), findsOneWidget);
    }, () => fakeServer(role: 'OWNER'));
  });

  testWidgets('a member does not see owner-only buttons', (tester) async {
    await http.runWithClient(() async {
      await openKanban(tester);

      expect(find.text('Write docs'), findsOneWidget);
      expect(find.byTooltip('Create task'), findsNothing);
      expect(find.byTooltip('Manage labels'), findsNothing);
    }, () => fakeServer(role: 'MEMBER'));
  });

  testWidgets('shows a retry when tasks cannot be loaded, then recovers', (
    tester,
  ) async {
    var serverUp = false;

    await http.runWithClient(() async {
      await openKanban(tester);

      expect(find.text('Could not load tasks.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      serverUp = true;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Could not load tasks.'), findsNothing);
      expect(find.text('Write docs'), findsOneWidget);
    }, () => fakeServer(isUp: () => serverUp));
  });
}
