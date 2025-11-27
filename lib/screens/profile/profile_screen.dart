import 'package:flutter/material.dart';
import '../../widgets/profile_header.dart';
import '../../widgets/profile_tile.dart';

class ProfileScreen extends StatelessWidget {
  final Map<String, dynamic>? user;
  // `ProfileScreen` mostra informació bàsica de l'usuari i accions relacionades
  // (editar perfil, les meves reserves, mètodes de pagament, tancar sessió).
  const ProfileScreen({Key? key, this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final name = (user != null && user!['firstName'] != null)
        ? user!['firstName']
        : 'Usuari';
    final email = (user != null && user!['email'] != null)
        ? user!['email']
        : 'email@exemple.com';

    return Scaffold(
      appBar: AppBar(title: Text('Perfil'), backgroundColor: Color(0xFF1565C0)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ProfileHeader(name: name, email: email),
            SizedBox(height: 12),
            ProfileTile(
              icon: Icons.edit,
              title: 'Edita el perfil',
              subtitle: 'Canvia nom, email i telèfon',
              onTap: () {
                // TODO: navegar a l'editor de perfil
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Funció Edita el perfil (pendent)')),
                );
              },
            ),
            ProfileTile(
              icon: Icons.book_online,
              title: 'Les meves reserves',
              subtitle: 'Veure i gestionar',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Veure reserves (pendent)')),
                );
              },
            ),
            ProfileTile(
              icon: Icons.payment,
              title: 'Mètodes de pagament',
              subtitle: 'Targetes i facturació',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Mètodes de pagament (pendent)')),
                );
              },
            ),
            ProfileTile(
              icon: Icons.exit_to_app,
              title: 'Tancar sessió',
              subtitle: 'Sortir de BookAir',
              onTap: () {
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/welcome', (route) => false);
              },
            ),
          ],
        ),
      ),
    );
  }
}
