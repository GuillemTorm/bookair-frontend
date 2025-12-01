import 'package:flutter/material.dart';
import '../../utils/auth_service.dart';

// `LoginScreen` — pantalla per autenticar usuaris.
// - Recull `email` i `password` i crida `AuthService.login`.
// - Si l'autenticació és correcta es navega a `/home` amb l'objecte user.

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final authService = AuthService();
  String error = '';
  bool _obscure = true;

  void _login() async {
    setState(() => error = '');
    final user = await authService.login(
      emailController.text,
      passwordController.text,
    );
    final jwt = user != null ? (user['token'] ?? user['accessToken']) : null;
    if (user != null && jwt != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Benvingut, ${user['firstName'] ?? 'usuari'}')),
      );
      Future.delayed(Duration(milliseconds: 300), () {
        Navigator.pushReplacementNamed(context, '/home', arguments: user);
      });
    } else {
      setState(() => error = 'Credencials incorrectes o token no rebut');
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12.0);

    return Scaffold(
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0D47A1), Color(0xFF1565C0)],
              ),
            ),
          ),

          // Large translucent plane accent
          Positioned(
            right: -80,
            top: -40,
            child: Transform.rotate(
              angle: -0.2,
              child: Icon(
                Icons.flight,
                size: 260,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28.0,
                  vertical: 32,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.flight_takeoff, size: 64, color: Colors.white),
                    SizedBox(height: 12),
                    Text(
                      'BOOKAIR',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    SizedBox(height: 28),

                    Container(
                      padding: EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 10,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'E-MAIL',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'correu@mail.com',
                              hintStyle: TextStyle(color: Colors.white54),
                              filled: true,
                              fillColor: Colors.black.withOpacity(0.25),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: radius,
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          SizedBox(height: 14),

                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'CONTRASENYA',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          TextField(
                            controller: passwordController,
                            obscureText: _obscure,
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Contrasenya',
                              hintStyle: TextStyle(color: Colors.white54),
                              filled: true,
                              fillColor: Colors.black.withOpacity(0.25),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.white70,
                                ),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: radius,
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),

                          SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {},
                              child: Text(
                                '¿Has oblidat la contrasenya?',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                          ),

                          SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF4FC3F7),
                                foregroundColor: Color(0xFF062F4F),
                                padding: EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              child: Text('Iniciar'),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 18),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/register'),
                      child: Text(
                        'Crear compte',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    if (error.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: Text(
                          error,
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
