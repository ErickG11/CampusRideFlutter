import 'package:flutter/material.dart';

import '../core/storage/token_storage.dart';
import '../features/auth/login_page.dart';
import 'tabs/create_ride_tab.dart';
import 'tabs/search_tab.dart';

class DriverPanelScreen extends StatefulWidget {
  const DriverPanelScreen({super.key});

  @override
  State<DriverPanelScreen> createState() => _DriverPanelScreenState();
}

class _DriverPanelScreenState extends State<DriverPanelScreen> {
  int _idx = 0;

  Future<void> _logout() async {
    await TokenStorage.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const CreateRideTab(),
      const SearchTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("CampusRide - Driver"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: pages[_idx],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _idx,
        onTap: (v) => setState(() => _idx = v),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.add_road), label: "Crear"),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Buscar"),
        ],
      ),
    );
  }
}
