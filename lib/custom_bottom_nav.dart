import 'package:flutter/material.dart';
import 'main.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int)? onTap;

  const CustomBottomNav({
    Key? key, 
    required this.currentIndex,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color tabBarColor = const Color(0xFF1B4332);
    final Color inactiveColor = Colors.white;

    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: tabBarColor,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(child: _buildNavItem(context, Icons.home, "Inicio", 0, inactiveColor)),
          Expanded(child: _buildNavItem(context, Icons.handshake_outlined, "Servicios", 1, inactiveColor)),
          Expanded(child: _buildNavItem(context, Icons.groups_outlined, "Proyectos", 2, inactiveColor)),
          Expanded(child: _buildNavItem(context, Icons.request_quote_outlined, "Presupuestos", 3, inactiveColor)),
          Expanded(child: _buildNavItem(context, Icons.phone_in_talk_outlined, "Contacto", 4, inactiveColor)),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, String label, int index, Color inactiveColor) {
    bool isActive = currentIndex == index;
    return GestureDetector(
      onTap: () {
        if (isActive) return;
        
        if (onTap != null) {
          // Si estamos en MainScaffold, usamos su función para cambiar la pestaña
          onTap!(index);
        } else {
          // Si estamos en otra pantalla (como AlbumDetalleScreen), navegamos al MainScaffold
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => MainScaffold(initialIndex: index)),
            (route) => false,
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? const Color(0xFF1B4332) : inactiveColor,
              size: 28,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.black87 : inactiveColor,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
