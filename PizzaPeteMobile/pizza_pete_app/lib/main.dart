import 'package:flutter/material.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'services/pizza_api_service.dart';
import 'pizza_pete_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PizzaPeteTheme.load();
  runApp(const PizzaPeteApp());
}

class PizzaPeteApp extends StatelessWidget {
  const PizzaPeteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: PizzaPeteTheme.mode,
      builder: (context, mode, _) => MaterialApp(
        title: 'Pizza Pete\'s',
        debugShowCheckedModeBanner: false,
        theme: PizzaPeteTheme.light,
        darkTheme: PizzaPeteTheme.dark,
        themeMode: mode,
        home: const RootGate(),
      ),
    );
  }
}

class RootGate extends StatefulWidget {
  const RootGate({super.key});

  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> {
  final _api = PizzaApiService();
  bool _checking = true;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final valid = await _api.hasToken();
    if (!mounted) return;
    setState(() {
      _loggedIn = valid;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_loggedIn) {
      return HomeScreen(
        isGuest: true,
        onSignIn: () {
          Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => AuthScreen(
              onAuthenticated: () {
                Navigator.of(context).pop();
                setState(() => _loggedIn = true);
              },
            ),
          ));
        },
      );
    }

    return const HomeScreen();
  }
}
