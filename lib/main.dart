import 'package:flutter/material.dart';
import 'inicio.dart';
import 'contacto_screen.dart';
import 'presupuesto_screen.dart';
import 'proyectos_screen.dart';
import 'servicios_screen.dart';
import 'custom_bottom_nav.dart';

void main() {
  runApp(const ProReformasApp());
}

class ProReformasApp extends StatelessWidget {
  const ProReformasApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pro Reformas Valencia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto', // Modern sans-serif default
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFFF0F0F2), // Light gray background
      ),
      home: const MainScaffold(),
    );
  }
}

class MainScaffold extends StatefulWidget {
  final int initialIndex;
  const MainScaffold({Key? key, this.initialIndex = 0}) : super(key: key);

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  late int _currentIndex;
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _screens = [
      const InicioScreen(),
      const ServiciosScreen(),
      const ProyectosScreen(),
      const PresupuestoScreen(),
      const ContactoScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
