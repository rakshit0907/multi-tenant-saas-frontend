import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:saas_app/main.dart';

Finder get loginButton => find.widgetWithText(ElevatedButton, 'Login');

Future<void> openLoginAndTypeCredentials(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: LoginPage()));
  await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
  await tester.enterText(find.byType(TextField).at(1), 'secret123');
}

Future<void> tapLoginAndWait(WidgetTester tester) async {
  await tester.tap(loginButton);
  await tester.pump(); // the request starts
  await tester.pump(); // the answer arrives
  await tester.pump(const Duration(milliseconds: 100)); // the snackbar shows
}

void main() {
  testWidgets('shows the server message when login is rejected', (
    tester,
  ) async {
    await http.runWithClient(
      () async {
        await openLoginAndTypeCredentials(tester);
        await tapLoginAndWait(tester);

        expect(find.text('Invalid credentials'), findsOneWidget);
      },
      () => MockClient(
        (request) async =>
            http.Response(jsonEncode({'message': 'Invalid credentials'}), 401),
      ),
    );
  });

  testWidgets('joins validation messages into one readable line', (
    tester,
  ) async {
    await http.runWithClient(
      () async {
        await openLoginAndTypeCredentials(tester);
        await tapLoginAndWait(tester);

        expect(
          find.text('email must be an email, password should not be empty'),
          findsOneWidget,
        );
      },
      () => MockClient(
        (request) async => http.Response(
          jsonEncode({
            'message': [
              'email must be an email',
              'password should not be empty',
            ],
          }),
          400,
        ),
      ),
    );
  });

  testWidgets('shows a friendly message when the server cannot be reached', (
    tester,
  ) async {
    await http.runWithClient(
      () async {
        await openLoginAndTypeCredentials(tester);
        await tapLoginAndWait(tester);

        expect(find.text('Unable to connect to the server'), findsOneWidget);
      },
      () => MockClient((request) async {
        throw http.ClientException('no route to host');
      }),
    );
  });

  testWidgets('shows a spinner while the request runs, then the button', (
    tester,
  ) async {
    final answer = Completer<http.Response>();

    await http.runWithClient(() async {
      await openLoginAndTypeCredentials(tester);

      await tester.tap(loginButton);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(loginButton, findsNothing);

      answer.complete(
        http.Response(jsonEncode({'message': 'Invalid credentials'}), 401),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(loginButton, findsOneWidget);
    }, () => MockClient((request) => answer.future));
  });
}
