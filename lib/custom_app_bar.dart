import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Color backgroundColor;

  const CustomAppBar({
    Key? key, 
    this.backgroundColor = const Color(0xFF1B4332), // Default dark green
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: backgroundColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Hamburger Menu Icon
            IconButton(
              icon: const Icon(Icons.menu, color: Colors.white, size: 40),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
            // Custom Logo Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon placeholder (using Material house for now)
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.greenAccent[700],
                      boxShadow: [
                         BoxShadow(
                          color: Colors.black26, 
                          blurRadius: 2, offset: Offset(0, 1)
                        )
                      ]
                    ),
                    padding: const EdgeInsets.all(4),
                    child: const Icon(
                      Icons.home,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Logo Text
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontStyle: FontStyle.italic,
                            fontSize: 16,
                          ),
                          children: [
                            const TextSpan(
                              text: 'PRO REFORMAS ',
                              style: TextStyle(color: Colors.black),
                            ),
                            TextSpan(
                              text: 'VALENCIA',
                              style: TextStyle(color: Colors.greenAccent[700]), // Bright green
                            ),
                          ],
                        ),
                      ),
                      const Text(
                        'calidad y servicio al mejor precio',
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 9,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(80.0); // Slightly taller for the custom pill
}
