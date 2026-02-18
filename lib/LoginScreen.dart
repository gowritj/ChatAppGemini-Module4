import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:module/Register%20Screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool _loading = false;

Future<void> login() async {
if (emailController.text.trim().isEmpty || passwordController.text.trim().isEmpty) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Email and password required')),
  );
  return;
}

setState(() => _loading = true);

try {
  final email = emailController.text.trim();
  final password = passwordController.text.trim();

  await FirebaseAuth.instance.signInWithEmailAndPassword(
    email: email,
    password: password,
  );

  } on FirebaseAuthException catch (e) {

    String message;

    switch (e.code) {
      case 'user-not-found':
        message = 'No user found for that email';
        break;

      case 'wrong-password':
        message = 'Incorrect password';
        break;

      case 'invalid-email':
        message = 'Invalid email address';
        break;

      case 'user-disabled':
        message = 'User account disabled';
        break;

      case 'too-many-requests':
        message = 'Too many attempts. Try later';
        break;

      case 'network-request-failed':
        message = 'Check your internet connection';
        break;

      default:
        message = e.message ?? 'Login failed';
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );

  } catch (e) {

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Unexpected error: $e')),
    );

  } finally {

    if (mounted) {
      setState(() => _loading = false);
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email")),
            TextField(controller: passwordController, decoration: const InputDecoration(labelText: "Password"), obscureText: true),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _loading ? null : login, child: _loading ? const CircularProgressIndicator() : const Text("Login")),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
              child: const Text("Register"),
            )
          ],
        ),
      ),
    );
  }
}