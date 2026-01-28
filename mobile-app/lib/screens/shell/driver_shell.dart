import 'package:flutter/material.dart';
import '../tabs/driver_home_tab.dart';
import '../tabs/create_ride_tab.dart';
import '../tabs/account_tab.dart';

class DriverShell extends StatefulWidget {
  const DriverShell({super.key});

  @override
  State<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends State<DriverShell> {
  int _idx = 0;

  final _pages = const [
    DriverHomeTab(),
    CreateRideTab(),
    AccountTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Panel Conductor")),
      body: _pages[_idx],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _idx,
        onTap: (i) => setState(() => _idx = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: "Mis rutas"),
          BottomNavigationBarItem(icon: Icon(Icons.add_road), label: "Crear"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Cuenta"),
        ],
      ),
    );
  }
}
