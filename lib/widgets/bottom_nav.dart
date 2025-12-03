import 'package:flutter/material.dart';

// Widget: barra de navegació inferior reutilitzable
// - `currentIndex`: índex de l'element seleccionat (comença per 0)
// - `onTap`: callback que s'executa quan l'usuari prem una pestanya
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
    final items = [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
      BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explore'),
      BottomNavigationBarItem(
        icon: Icon(Icons.receipt_long),
        label: 'My Bookings',
      ),
      BottomNavigationBarItem(icon: Icon(Icons.local_offer), label: 'Pricing'),
      BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
    ];
    final safeIndex = _clampIndex(currentIndex, items.length);
    final selectedColor = highlightActive ? Color(0xFF4FC3F7) : Colors.white70;

    return BottomNavigationBar(
      // Índex actual — serveix per destacar l'element actiu
      currentIndex: safeIndex,
      // Interceptem el tap per imprimir debug i forwardar el callback
      onTap: (i) {
        // Missatge de debug: útil quan proves en dispositiu físic
        debugPrint('[BottomNav] tapped index: $i');
        // Si hi ha un callback extern, el cridem amb l'índex
        if (onTap != null) onTap!(i);
      },

      // colors de fons i selecció
      backgroundColor: Color(0xFF0B254A),
      selectedItemColor: selectedColor,
      unselectedItemColor: Colors.white70,
      selectedIconTheme: IconThemeData(color: selectedColor),
      unselectedIconTheme: const IconThemeData(color: Colors.white70),

      // Elements de la barra (ordre i icones)
      items: items,

      // Tipus: fix per mostrar tots els elements encara que siguin més de 3
      type: BottomNavigationBarType.fixed,
    );
  }

  int _clampIndex(int index, int length) {
    if (index < 0) return 0;
    if (index >= length) return length - 1;
    return index;
  }
}
