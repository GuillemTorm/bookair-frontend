import 'package:flutter/material.dart';
import '../../widgets/profile_header.dart';
import '../../widgets/profile_tile.dart';
import '../../widgets/bottom_nav.dart';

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
              title: 'Edit your profile',
              subtitle: 'Change your name, email, and phone',
              onTap: () {
                // TODO: navigate to profile editor
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Edit profile function (pending)')),
                );
              },
            ),
            ProfileTile(
              icon: Icons.book_online,
              title: 'My bookings',
              subtitle: 'View and manage',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('View bookings (pending)')),
                );
              },
            ),
            ProfileTile(
              icon: Icons.payment,
              title: 'Payment methods',
              subtitle: 'Cards and billing',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Payment methods (pending)')),
                );
              },
            ),
            ProfileTile(
              icon: Icons.exit_to_app,
              title: 'Log out',
              subtitle: 'Exit BookAir',
              onTap: () {
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/welcome', (route) => false);
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: 4, // Profile
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/home');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/explore');
              break;
            case 2:
              Navigator.pushReplacementNamed(context, '/mybookings');
              break;
            case 3:
              Navigator.pushReplacementNamed(context, '/promo');
              break;
            case 4:
              // Ja estàs al perfil
              break;
          }
        },
      ),
    );
  }
}
