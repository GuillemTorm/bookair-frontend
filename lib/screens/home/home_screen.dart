import 'package:flutter/material.dart';
import '../../widgets/home_header.dart';
import '../../widgets/destination_grid.dart';
import '../../widgets/promo_card.dart';
import '../../widgets/bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic>? user;
  const HomeScreen({Key? key, this.user}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final name = (widget.user != null && widget.user!['firstName'] != null)
        ? widget.user!['firstName']
        : 'Usuari';
    // Scaffold principal de la pantalla Home
    // `_currentIndex` controla quina pestanya està seleccionada.
    return Scaffold(
      backgroundColor: Color(0xFF071233),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(name: name),
              SizedBox(height: 18),
              Text(
                'Popular Destinations',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 12),
              DestinationGrid(),
              SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Latest Promotions',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'See All',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              PromoCard(),
              SizedBox(height: 80),
            ],
          ),
        ),
      ),
      // Barra de navegació inferior: el `BottomNav` rep un `onTap` que
      // pot navegar a la pantalla de perfil quan es prem la pestanya 'Profile'.
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: (i) {
          // Si l'usuari prem la darrera pestanya (Profile), fem una navegació
          if (i == 4) {
            // Passem l'usuari com a arguments perquè el `ProfileScreen` el mostri
            Navigator.of(context).pushNamed('/profile', arguments: widget.user);
            return;
          }
          // Per a les altres pestanyes actualitzem l'estat local
          setState(() => _currentIndex = i);
        },
      ),
    );
  }
}
