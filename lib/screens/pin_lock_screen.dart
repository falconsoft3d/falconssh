import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';

class PinLockScreen extends StatefulWidget {
  final Widget child;
  const PinLockScreen({super.key, required this.child});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final TextEditingController _controller = TextEditingController();
  String _errorText = '';

  void _verifyPin() {
    final settings = context.read<SettingsProvider>();
    if (_controller.text == settings.pin) {
      settings.authenticate();
      _controller.clear();
      setState(() {
        _errorText = '';
      });
    } else {
      setState(() {
        _errorText = 'PIN incorrecto';
        _controller.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    if (!settings.pinEnabled || settings.isAuthenticated) {
      return widget.child;
    }

    return Scaffold(
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_person_outlined, size: 80, color: AppTheme.primaryColor),
            const SizedBox(height: 24),
            const Text(
              'Falcon SSH\nBloqueado',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'Ingresa tu PIN para continuar',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, letterSpacing: 20),
              decoration: InputDecoration(
                counterText: '',
                errorText: _errorText.isEmpty ? null : _errorText,
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                if (value.length == 4) {
                  _verifyPin();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
