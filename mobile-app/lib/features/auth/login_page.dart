import 'package:flutter/material.dart';

import '../../core/storage/token_storage.dart';
import '../../core/services/auth_service.dart';
import '../../screens/home_screen.dart';
import '../../screens/driver_panel_screen.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _loading = false;
  String? _error;

  Future<void> _doLogin() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final token = await AuthService.login(
        username: _userCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );

      await TokenStorage.saveToken(token);

      final me = await AuthService.me(token: token);
      final role = (me["role"] ?? "").toString().toLowerCase();

      if (!mounted) return;

      if (role == "driver" || role == "conductor") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DriverPanelScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _userCtrl,
              decoration: const InputDecoration(labelText: "Username"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _doLogin,
                child: Text(_loading ? "Entrando..." : "Login"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
