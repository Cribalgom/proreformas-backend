import 'package:flutter/material.dart';
import 'main.dart';
import 'presupuesto_screen.dart';

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({Key? key}) : super(key: key);

  void _navigateToTab(BuildContext context, int index) {
    // Cerramos el drawer primero
    Navigator.pop(context);
    // Navegamos al MainScaffold con el tab especificado, reseteando la pila de rutas
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => MainScaffold(initialIndex: index)),
      (route) => false,
    );
  }

  void _navigateToPresupuesto(BuildContext context) {
    Navigator.pop(context); // Cerrar drawer
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PresupuestoScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF1B4332);
    
    return Drawer(
      backgroundColor: const Color(0xFFF8FAFC),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 30, left: 20, right: 20),
            color: primaryColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.home,
                    color: Colors.greenAccent[700],
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      fontSize: 22,
                    ),
                    children: [
                      const TextSpan(
                        text: 'PRO REFORMAS\n',
                        style: TextStyle(color: Colors.white),
                      ),
                      TextSpan(
                        text: 'VALENCIA',
                        style: TextStyle(color: Colors.greenAccent[400]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                _buildDrawerItem(
                  icon: Icons.home_outlined,
                  title: 'Inicio',
                  onTap: () => _navigateToTab(context, 0),
                ),
                _buildDrawerItem(
                  icon: Icons.handshake_outlined,
                  title: 'Servicios',
                  onTap: () => _navigateToTab(context, 1),
                ),
                _buildDrawerItem(
                  icon: Icons.groups_outlined,
                  title: 'Proyectos',
                  onTap: () => _navigateToTab(context, 2),
                ),
                _buildDrawerItem(
                  icon: Icons.request_quote_outlined,
                  title: 'PRESUPUESTOS',
                  onTap: () => _navigateToTab(context, 3),
                  isHighlighted: true,
                ),
                const Divider(height: 30),
                _buildDrawerItem(
                  icon: Icons.phone_in_talk_outlined,
                  title: 'Contacto',
                  onTap: () => _navigateToTab(context, 4),
                ),
              ],
            ),
          ),
          // Footer
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Versión 1.0.0',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isHighlighted = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isHighlighted ? const Color(0xFF1B4332) : Colors.black87,
        size: 26,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isHighlighted ? const Color(0xFF1B4332) : Colors.black87,
          fontSize: 16,
          fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}
