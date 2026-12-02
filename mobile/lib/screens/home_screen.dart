import 'package:flutter/material.dart';
import '../api.dart';
import 'dashboard_tab.dart';
import 'equipment_tab.dart';
import 'login_screen.dart';
import 'maintenance_tab.dart';
import 'requests_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _idx = 0;

  static const _titles = ['Сводка', 'Оборудование', 'Заявки', 'График ТО'];
  static const _pages = [
    DashboardTab(),
    EquipmentTab(),
    RequestsTab(),
    MaintenanceTab(),
  ];

  void _logout() {
    Api.logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_idx]),
        actions: [
          if (Api.userName != null)
            Center(child: Text('${Api.userName} (${Api.userRole ?? ''})  ')),
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: _pages[_idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Сводка'),
          NavigationDestination(icon: Icon(Icons.precision_manufacturing), label: 'Оборудование'),
          NavigationDestination(icon: Icon(Icons.assignment), label: 'Заявки'),
          NavigationDestination(icon: Icon(Icons.build_circle), label: 'График ТО'),
        ],
      ),
    );
  }
}
