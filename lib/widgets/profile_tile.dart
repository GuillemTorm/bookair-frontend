import 'package:flutter/material.dart';

// `ProfileTile` — element de llista reutilitzable per la pantalla de perfil.
// Rep una icona, títol, subtítol i un `onTap` per gestionar l'acció.

class ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  const ProfileTile({
    Key? key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: Icon(icon, color: Color(0xFF1565C0)),
        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle!) : null,
        trailing: Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
