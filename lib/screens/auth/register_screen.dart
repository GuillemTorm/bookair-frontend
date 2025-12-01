import 'package:flutter/material.dart';
import '../../utils/auth_service.dart';

// `RegisterScreen` — pantalla per crear un nou usuari.
// - Fa validacions bàsiques al client (contrasenyes coincidents, camps no buits).
// - Crida `AuthService.register` i mostra feedback (SnackBar) segons el resultat.

class RegisterScreen extends StatefulWidget {
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final birthDateController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final authService = AuthService();
  String error = '';
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _passwordsMatch = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // Rebuild when fields change so the submit button updates
    firstNameController.addListener(_onFormChanged);
    lastNameController.addListener(_onFormChanged);
    emailController.addListener(_onFormChanged);
    passwordController.addListener(_onFormChanged);
    confirmPasswordController.addListener(_onFormChanged);
  }

  void _onFormChanged() {
    setState(() {
      _passwordsMatch =
          passwordController.text == confirmPasswordController.text;
      if (_passwordsMatch && error.isNotEmpty) error = '';
    });
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    birthDateController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    return firstNameController.text.trim().isNotEmpty &&
        lastNameController.text.trim().isNotEmpty &&
        emailController.text.trim().isNotEmpty &&
        passwordController.text.isNotEmpty &&
        _passwordsMatch;
  }

  void _register() async {
    if (_loading) return;
    // client-side validation: passwords must match
    if (passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      setState(() => error = 'Introdueix la contrasenya i la confirmació');
      return;
    }
    if (passwordController.text != confirmPasswordController.text) {
      setState(() => error = 'Les contrasenyes no coincideixen');
      return;
    }
    setState(() {
      _loading = true;
      error = '';
    });
    final userData = {
      'firstName': firstNameController.text,
      'lastName': lastNameController.text,
      'email': emailController.text,
      'phone': phoneController.text,
      'birthDate': birthDateController.text, // Format: yyyy-MM-dd
      'password': passwordController.text,
    };
    final user = await authService.register(userData);
    setState(() => _loading = false);
    final jwt = user != null ? (user['token'] ?? user['accessToken']) : null;
    if (user != null && jwt != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Registre correcte')));
      Future.delayed(Duration(milliseconds: 300), () {
        Navigator.pushReplacementNamed(context, '/home', arguments: user);
      });
    } else {
      setState(() => error = 'Error al registrar o token no rebut');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No s'ha pogut connectar amb el servidor")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12.0);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF1565C0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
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
                    'Crear compte',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 20),

                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: firstNameController,
                          style: TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Nom',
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
                        SizedBox(height: 12),
                        TextField(
                          controller: lastNameController,
                          style: TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Cognom',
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
                        SizedBox(height: 12),
                        TextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Email',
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
                        SizedBox(height: 12),
                        TextField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          style: TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Telèfon',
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
                        SizedBox(height: 12),
                        TextField(
                          controller: birthDateController,
                          style: TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: 'Data naixement (yyyy-MM-dd)',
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
                        SizedBox(height: 12),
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
                        SizedBox(height: 12),
                        TextField(
                          controller: confirmPasswordController,
                          obscureText: _obscureConfirm,
                          style: TextStyle(color: Colors.white),
                          onChanged: (v) {
                            setState(() {
                              _passwordsMatch =
                                  passwordController.text ==
                                  confirmPasswordController.text;
                              if (_passwordsMatch) error = '';
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Repeteix la contrasenya',
                            hintStyle: TextStyle(color: Colors.white54),
                            filled: true,
                            fillColor: Colors.black.withOpacity(0.25),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.white70,
                              ),
                              onPressed: () => setState(
                                () => _obscureConfirm = !_obscureConfirm,
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: radius,
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        SizedBox(height: 8),
                        if (!_passwordsMatch)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Les contrasenyes no coincideixen',
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 12,
                              ),
                            ),
                          ),

                        SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              if (_canSubmit && !_loading) {
                                _register();
                              } else if (!_loading) {
                                final missing = <String>[];
                                if (firstNameController.text.trim().isEmpty)
                                  missing.add('Nom');
                                if (lastNameController.text.trim().isEmpty)
                                  missing.add('Cognom');
                                if (emailController.text.trim().isEmpty)
                                  missing.add('Email');
                                if (passwordController.text.isEmpty)
                                  missing.add('Contrasenya');
                                if (!_passwordsMatch)
                                  missing.add('Les contrasenyes');
                                final msg = missing.isEmpty
                                    ? 'Completa el formulari correctament'
                                    : 'Falten: ${missing.join(', ')}';
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(SnackBar(content: Text(msg)));
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _canSubmit
                                  ? Color(0xFF4FC3F7)
                                  : Colors.grey.shade500,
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
                            child: _loading
                                ? SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                    ),
                                  )
                                : Text('Registrar'),
                          ),
                        ),
                        if (error.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 12.0),
                            child: Text(
                              error,
                              style: TextStyle(color: Colors.redAccent),
                            ),
                          ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Tornar',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
