import 'package:flutter/material.dart';

// `ProfileHeader` — capçalera senzilla per la pantalla de perfil.
// Mostra avatar, nom i correu de l'usuari.

class ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  const ProfileHeader({Key? key, required this.name, required this.email})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: Colors.white24,
            child: Icon(Icons.flight, color: Colors.white, size: 34),
          ),
          SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6),
              Text(email, style: TextStyle(color: Colors.white70)),
            ],
          ),
        ],
      ),
    );
  }
}
