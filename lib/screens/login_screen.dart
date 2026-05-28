import 'dart:async';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController pinController = TextEditingController();

  final AuthService authService = AuthService();

  int loginAttempt = 0;
  bool isLocked = false;
  int countdown = 30;

  @override
  void initState() {
    super.initState();
    loadAttempt();
  }

  Future<void> loadAttempt() async {
    int savedAttempt = await authService.getLoginAttempt();

    setState(() {
      loginAttempt = savedAttempt;
    });
  }

  Future<void> login() async {
    debugPrint(
      'login() called — isLocked: $isLocked, loginAttempt: $loginAttempt',
    );

    if (isLocked) {
      debugPrint('login() blocked because isLocked == true');
      return;
    }

    final String pin = pinController.text.trim();

    if (pin.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Input kosong'),
          content: const Text('Masukkan PIN'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    if (!RegExp(r'^\d+$').hasMatch(pin)) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Format salah'),
          content: const Text('PIN hanya boleh angka'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    if (pin.length < 4) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('PIN pendek'),
          content: const Text('PIN minimal 4 digit'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    bool success = await authService.validatePin(pin);
    debugPrint('Login success: $success');

    if (success) {
      await authService.resetLoginAttempt();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Login berhasil')));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      loginAttempt++;

      await authService.saveLoginAttempt(loginAttempt);
      debugPrint('Login attempt: $loginAttempt');

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('PIN salah ($loginAttempt/3)')));

      if (loginAttempt >= 3) {
        lockLogin();
      }
    }
  }

  void lockLogin() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Terlalu banyak percobaan login. Tunggu 30 detik'),
      ),
    );
    setState(() {
      isLocked = true;
      countdown = 30;
    });
    Timer.periodic(const Duration(seconds: 1), (timer) {
      debugPrint('lockLogin timer tick — countdown: $countdown');
      setState(() {
        countdown--;
      });

      if (countdown <= 0) {
        timer.cancel();
        debugPrint('lockLogin expired — unlocking and resetting attempts');

        authService.resetLoginAttempt();

        if (!mounted) return;

        setState(() {
          isLocked = false;
          loginAttempt = 0;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Secure Login')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'PIN',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLocked ? null : login,
              child: Text(isLocked ? 'Tunggu $countdown detik' : 'Login'),
            ),
          ],
        ),
      ),
    );
  }
}
