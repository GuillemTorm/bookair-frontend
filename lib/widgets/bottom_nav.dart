import 'package:flutter/material.dart';

// Widget: barra de navegació inferior reutilitzable
// - `currentIndex`: índex de l'element seleccionat (comença per 0)
// - `onTap`: callback que s'executa quan l'usuari prem una pestanya
class BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const BottomNav({Key? key, this.currentIndex = 0, this.onTap})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Retornem un `BottomNavigationBar` estàndard de Material
    return BottomNavigationBar(
      // Índex actual — serveix per destacar l'element actiu
      currentIndex: currentIndex,

      // Interceptem el tap per imprimir debug i forwardar el callback
      onTap: (i) {
        // Missatge de debug: útil quan proves en dispositiu físic
        debugPrint('[BottomNav] tapped index: $i');
        // Si hi ha un callback extern, el cridem amb l'índex
        if (onTap != null) onTap!(i);
      },

      // colors de fons i selecció
      backgroundColor: Color(0xFF0B254A),
      selectedItemColor: Color(0xFF4FC3F7),
      unselectedItemColor: Colors.white70,

      // Elements de la barra (ordre i icones)
      items: [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inici'),
        BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Explora'),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long),
          label: 'Les meves reserves',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.local_offer),
          label: 'Promocions',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
      ],

      // Tipus: fix per mostrar tots els elements encara que siguin més de 3
      type: BottomNavigationBarType.fixed,
    );
  }
}
