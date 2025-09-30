import 'package:flutter/material.dart';
import 'package:room21/prefs/prefs_auth.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _uCtrl = TextEditingController();
  final _pCtrl = TextEditingController();
  bool _isLoginMode = true;
  bool _obscure = true;
  bool _ready = false;
  bool _loggedIn = false;
  String? _user;

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final logged = await PrefsAuth.isLoggedIn();
    final user = await PrefsAuth.currentUser();
    setState(() {
      _loggedIn = logged;
      _user = user;
      _ready = true;
    });
  }

  void _show(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _submit() async {
    final u = _uCtrl.text.trim();
    final p = _pCtrl.text;
    if (u.isEmpty || p.isEmpty) {
      _show("Введите логин и пароль");
      return;
    }
    bool ok;
    if (_isLoginMode) {
      ok = await PrefsAuth.login(u, p);
      if (ok) {
        _show("Добро пожаловать, $u");
        await _checkAuth();
      } else {
        _show("Неверные данные");
      }
    } else {
      ok = await PrefsAuth.register(u, p);
      if (ok) {
        _show("Аккаунт создан. Вошли как $u");
        await _checkAuth();
      } else {
        _show("Регистрация невозможна (уже существует)");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_loggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text("Главная")),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Welcome, $_user!"),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  await PrefsAuth.logout();
                  await _checkAuth();
                },
                child: const Text("Logout"),
              ),
              const SizedBox(height: 9),
              ElevatedButton(
                onPressed: () async {
                  await PrefsAuth.wipe();
                  await _checkAuth();
                },
                child: const Text("Удалить аккаунт"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isLoginMode ? "Login" : "Register"),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _isLoginMode = !_isLoginMode;
              });
            },
            child: Text(
              _isLoginMode ? "Регистрация" : "Войти",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _uCtrl,
              decoration: const InputDecoration(labelText: "Login"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pCtrl,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: "Password",
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscure = !_obscure;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              child: Text(_isLoginMode ? "Login" : "Register"),
            ),
          ],
        ),
      ),
    );
  }
}
