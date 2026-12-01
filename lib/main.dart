import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/dashboard_screen.dart';
import 'screens/history_screen.dart';
import 'services/mqtt_service.dart';
import 'theme/lumen_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LumenIoTApp());
}

/// Root widget configuring the Provider state and Material 3 dark theme.
class LumenIoTApp extends StatelessWidget {
  final MqttService? mqttService;
  final bool autoConnect;

  const LumenIoTApp({
    super.key,
    this.mqttService,
    this.autoConnect = true,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MqttService>(
      create: (_) {
        final service = mqttService ?? MqttService();
        if (autoConnect) {
          service.connect();
        }
        return service;
      },
      child: MaterialApp(
        title: 'LUMEN IoT',
        debugShowCheckedModeBanner: false,
        theme: LumenTheme.buildDarkTheme(),
        home: const MainNavigationShell(),
      ),
    );
  }
}

/// Hosts the bottom navigation bar between Dashboard and History views.
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = <Widget>[
    DashboardScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: LumenTheme.borderSubtle, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (int index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history_rounded),
              label: 'Historial',
            ),
          ],
        ),
      ),
    );
  }
}
