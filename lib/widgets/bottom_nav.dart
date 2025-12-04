// Widget: barra de navegació inferior reutilitzable
// - `currentIndex`: índex de l'element seleccionat (comença per 0)
// - `onTap`: callback que s'executa quan l'usuari prem una pestanya
import 'package:flutter/material.dart';

class BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;
  final bool highlightActive;

  const BottomNav({
    Key? key,
    this.currentIndex = 0,
    this.onTap,
    this.highlightActive = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Retornem un `BottomNavigationBar` estàndard de Material
    final safeIndex = _clampIndex(currentIndex, 5);
    final selectedColor = highlightActive ? Color(0xFF4FC3F7) : Colors.white70;

    final items = [
      BottomNavigationBarItem(
        icon: NavIcon(icon: Icons.home, isActive: safeIndex == 0),
        label: '',
      ),
      BottomNavigationBarItem(
        icon: NavIcon(icon: Icons.explore, isActive: safeIndex == 1),
        label: '',
      ),
      BottomNavigationBarItem(
        icon: NavIcon(icon: Icons.receipt_long, isActive: safeIndex == 2),
        label: '',
      ),
      BottomNavigationBarItem(
        icon: NavIcon(icon: Icons.local_offer, isActive: safeIndex == 3),
        label: '',
      ),
      BottomNavigationBarItem(
        icon: NavIcon(icon: Icons.person, isActive: safeIndex == 4),
        label: '',
      ),
    ];

    // Solució responsive: la barra ocupa tot l’ample, sense height fixa, i sempre dins SafeArea
    return SafeArea(
      top: false,
      left: false,
      right: false,
      bottom: true,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Color(0xFF0B254A),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.13),
              blurRadius: 10,
              offset: Offset(0, -1),
            ),
          ],
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          border: Border.all(color: Colors.white12, width: 1),
        ),
        child: BottomNavigationBar(
          currentIndex: safeIndex,
          onTap: (i) {
            debugPrint('[BottomNav] tapped index: $i');
            if (onTap != null) onTap!(i);
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: selectedColor,
          unselectedItemColor: Colors.white70,
          selectedIconTheme: IconThemeData(color: selectedColor, size: 24),
          unselectedIconTheme: const IconThemeData(
            color: Colors.white70,
            size: 20,
          ),
          items: items,
          type: BottomNavigationBarType.fixed,
          showUnselectedLabels: false,
          showSelectedLabels: false,
        ),
      ),
    );
  }

  // (Eliminada la classe _NavIcon duplicada i errònia)

  int _clampIndex(int index, int length) {
    if (index < 0) return 0;
    if (index >= length) return length - 1;
    return index;
  }
}

class NavIcon extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  const NavIcon({required this.icon, required this.isActive, Key? key})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: isActive ? Color(0x224FC3F7) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Icon(icon, size: isActive ? 22 : 18),
    );
  }
}
