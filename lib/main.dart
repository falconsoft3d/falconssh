import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/server_provider.dart';
import 'providers/command_provider.dart';
import 'providers/history_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/scheduled_task_provider.dart';
import 'screens/server_list_screen.dart';
import 'screens/pin_lock_screen.dart';
import 'theme/app_theme.dart';
import 'utils/sample_data_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Uncomment the next line to add sample data on first run
  // await SampleDataHelper.addSampleServers();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ServerProvider()),
        ChangeNotifierProvider(create: (_) => CommandProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => ScheduledTaskProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) => MaterialApp(
          title: 'Falcon SSH',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settings.themeMode,
          home: child,
        ),
        child: const PinLockScreen(child: ServerListScreen()),
      ),
    );
  }
}
