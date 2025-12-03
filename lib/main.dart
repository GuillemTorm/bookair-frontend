import 'package:flutter/material.dart';
import 'screens/explore/explore_screen.dart';
import 'screens/my_bookings_screen.dart';
import 'screens/promotions/promotions_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// `main.dart` — punt d'entrada de l'aplicació.
// Aquí definim les rutes de l'aplicació i la pantalla inicial.
// Les rutes retornen Widget(s) i, quan cal, extreuen `arguments`
// passats a través de `Navigator.pushNamed(..., arguments: ...)`.

import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/profile/profile_screen.dart';

Future<void> main() async {
  // Carrega variables d'entorn des de .env
  await dotenv.load(fileName: ".env");
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Desactiva la bandera 'DEBUG' a la cantonada superior dreta
      debugShowCheckedModeBanner: false,
      title: 'BookAir',
      initialRoute: '/welcome',
      routes: {
        '/welcome': (context) => WelcomeScreen(),
        '/login': (context) => LoginScreen(),
        '/register': (context) => RegisterScreen(),
        '/home': (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments
                  as Map<String, dynamic>?;
          return HomeScreen(user: args);
        },
        '/explore': (context) => ExploreScreen(),
        '/profile': (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments
                  as Map<String, dynamic>?;
          return ProfileScreen(user: args);
        },
        '/mybookings': (context) => MyBookingsScreen(),
        '/promo': (context) => PromotionsScreen(),
        // Altres rutes aquí
      },
    );
  }
}
