import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dashboard_page.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'splash_page.dart';
import 'pages/signup_page.dart';
import 'pages/verify_email_pending_page.dart';
import 'pages/forgot_password_page.dart';
import 'pages/reset_password_page.dart';
import 'dart:async';
import 'package:app_links/app_links.dart';
import 'pages/workspace_invite_page.dart';
import 'theme/app_theme.dart';
import 'services/api_service.dart';
import 'services/timeout_client.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
void main() {
  http.runWithClient(
    () => runApp(const MyApp()),
    () => TimeoutClient(http.Client()),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();

    _appLinks = AppLinks();
    _handleDeepLinks();
  }

  Future<void> _handleDeepLinks() async {
    final initialLink = await _appLinks.getInitialLink();

    if (initialLink != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _processDeepLink(initialLink);
      });
    }

    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      _processDeepLink(uri);
    });
  }

  void _processDeepLink(Uri uri) {
    debugPrint('DEEP LINK RECEIVED: $uri');

    if (uri.scheme == 'multisaas' && uri.host == 'reset-password') {
      final token = uri.queryParameters['token'];

      if (token != null && token.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          navigatorKey.currentState?.pushNamed(
            '/reset-password',
            arguments: token,
          );
        });
      }

      return;
    }

    if (uri.scheme == 'multisaas' && uri.host == 'workspace-invite') {
      final token = uri.queryParameters['token'];

      debugPrint('WORKSPACE INVITE TOKEN: $token');

      if (token != null && token.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          navigatorKey.currentState?.pushNamed(
            '/workspace-invite',
            arguments: token,
          );
        });
      }
    }
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,

      // 🚀 Splash is entry point
      home: const SplashPage(),

      routes: {
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const SignupPage(),
        '/dashboard': (context) => const DashboardPage(),
        '/verify-email-pending': (context) => const VerifyEmailPendingPage(),
        '/forgot-password': (context) => const ForgotPasswordPage(),
        '/reset-password': (context) => const ResetPasswordPage(),
        '/workspace-invite': (context) => const WorkspaceInvitePage(),
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;

  Future<void> login() async {
    if (loading) return;

    setState(() {
      loading = true;
    });

    try {
      final url = Uri.parse('${ApiService.baseUrl}/auth/login');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              "email": emailController.text.trim(),
              "password": passwordController.text,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString('token', data['token']);

        if (!mounted) return;

        final inviteToken =
            ModalRoute.of(context)?.settings.arguments as String?;

        if (inviteToken != null && inviteToken.isNotEmpty) {
          Navigator.pushReplacementNamed(
            context,
            '/workspace-invite',
            arguments: inviteToken,
          );
        } else {
          Navigator.pushReplacementNamed(context, '/dashboard');
        }
      } else {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data['message'] is List
                  ? (data['message'] as List).join(', ')
                  : (data['message']?.toString() ?? 'Login failed'),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to connect to the server')),
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),

            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/forgot-password');
              },
              child: const Text('Forgot Password?'),
            ),

            const SizedBox(height: 24),

            loading
                ? const CircularProgressIndicator()
                : ElevatedButton(onPressed: login, child: const Text("Login")),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, '/signup');
              },
              child: const Text("Create a new account"),
            ),
            TextButton(
              onPressed: () {
                final email = emailController.text.trim();

                if (email.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter your email first')),
                  );
                  return;
                }

                Navigator.pushNamed(
                  context,
                  '/verify-email-pending',
                  arguments: email,
                );
              },
              child: const Text('Resend verification email'),
            ),
          ],
        ),
      ),
    );
  }
}
