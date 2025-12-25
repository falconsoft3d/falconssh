import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes'),
      ),
      body: ListView(
        children: [
          _buildSectionHeader('Apariencia'),
          ListTile(
            leading: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: AppTheme.primaryColor),
            title: const Text('Modo Oscuro'),
            subtitle: Text(settings.themeMode == ThemeMode.system 
                ? 'Sistema' 
                : (settings.themeMode == ThemeMode.dark ? 'Activado' : 'Desactivado')),
            trailing: Switch(
              value: settings.themeMode == ThemeMode.dark,
              onChanged: (value) {
                settings.setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
              },
            ),
          ),
          const Divider(),
          _buildSectionHeader('Seguridad'),
          ListTile(
            leading: const Icon(Icons.lock_outline, color: AppTheme.primaryColor),
            title: const Text('Bloqueo por PIN'),
            subtitle: Text(settings.pinEnabled ? 'Protección activada' : 'Protección desactivada'),
            trailing: Switch(
              value: settings.pinEnabled,
              onChanged: (value) {
                if (value && settings.pin.isEmpty) {
                  _showSetPinDialog(context);
                } else {
                  settings.setPinEnabled(value);
                }
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.visibility_off_outlined, color: AppTheme.primaryColor),
            title: const Text('Modo Privado'),
            subtitle: const Text('Ocultar IPs y hosts con asteriscos'),
            trailing: Switch(
              value: settings.isPrivateMode,
              onChanged: (value) {
                settings.setPrivateMode(value);
              },
            ),
          ),
          if (settings.pinEnabled)
            ListTile(
              leading: const Icon(Icons.password, color: AppTheme.primaryColor),
              title: const Text('Cambiar PIN'),
              onTap: () => _showSetPinDialog(context),
            ),
          const Divider(),
          _buildSectionHeader('Acerca de'),
          const ListTile(
            leading: Icon(Icons.info_outline, color: AppTheme.primaryColor),
            title: Text('Falcon SSH v1.0.0'),
            subtitle: Text('Desarrollado con Flutter'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppTheme.primaryColor,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  void _showSetPinDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configurar PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Ingresa un PIN de 4 dígitos para proteger el acceso a la app.'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: '0000',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.length == 4) {
                final settings = context.read<SettingsProvider>();
                settings.setPin(controller.text);
                settings.setPinEnabled(true);
                Navigator.pop(context);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}
