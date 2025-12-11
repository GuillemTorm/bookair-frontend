import 'package:flutter/material.dart';
import '../../widgets/profile_header.dart';
import '../../widgets/profile_tile.dart';
import '../../widgets/bottom_nav.dart';
import '../../utils/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  final Map<String, dynamic>? user;
  const ProfileScreen({Key? key, this.user}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final user = await _authService.getUser();
    if (mounted) {
      setState(() {
        _user = user;
      });
    }
  }

  Future<void> _showEditProfileDialog() async {
    if (_user == null) return;

    final firstNameController = TextEditingController(text: _user!['firstName']);
    final lastNameController = TextEditingController(text: _user!['lastName']);
    final phoneController = TextEditingController(text: _user!['phone']);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: firstNameController,
                decoration: InputDecoration(labelText: 'First Name'),
              ),
              TextField(
                controller: lastNameController,
                decoration: InputDecoration(labelText: 'Last Name'),
              ),
              TextField(
                controller: phoneController,
                decoration: InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isLoading = true);
              
              // Only send fields that are allowed to be updated via PATCH
              final updatedData = {
                'firstName': firstNameController.text,
                'lastName': lastNameController.text,
                'phone': phoneController.text,
              };

              final result = await _authService.updateUser(updatedData);
              
              if (mounted) {
                setState(() {
                  _isLoading = false;
                  if (result != null) {
                    _user = result;
                  }
                });
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result != null 
                      ? 'Profile updated successfully' 
                      : 'Failed to update profile'),
                    backgroundColor: result != null ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _showChangeEmailDialog() async {
    if (_user == null) return;
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Email'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(labelText: 'New Email'),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(labelText: 'Current Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final newEmail = emailController.text.trim();
              final password = passwordController.text;
              
              if (newEmail.isEmpty || password.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please fill all fields')),
                );
                return;
              }

              Navigator.pop(context);
              setState(() => _isLoading = true);

              // 1. Verify password
              final isVerified = await _authService.verifyPassword(
                _user!['email'], 
                password
              );

              if (!isVerified) {
                if (mounted) {
                  setState(() => _isLoading = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Incorrect password'), backgroundColor: Colors.red),
                  );
                }
                return;
              }

              // 2. Update email using specific endpoint
              final result = await _authService.updateEmail(newEmail);

              if (mounted) {
                setState(() {
                  _isLoading = false;
                  if (result != null) _user = result;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result != null ? 'Email updated' : 'Failed to update email'),
                    backgroundColor: result != null ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _showChangePasswordDialog() async {
    if (_user == null) return;
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPasswordController,
              decoration: InputDecoration(labelText: 'Old Password'),
              obscureText: true,
            ),
            TextField(
              controller: newPasswordController,
              decoration: InputDecoration(labelText: 'New Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final oldPassword = oldPasswordController.text;
              final newPassword = newPasswordController.text;

              if (oldPassword.isEmpty || newPassword.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please fill all fields')),
                );
                return;
              }

              Navigator.pop(context);
              setState(() => _isLoading = true);

              // 1. Verify old password
              final isVerified = await _authService.verifyPassword(
                _user!['email'], 
                oldPassword
              );

              if (!isVerified) {
                if (mounted) {
                  setState(() => _isLoading = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Incorrect old password'), backgroundColor: Colors.red),
                  );
                }
                return;
              }

              // 2. Update password using specific endpoint
              final success = await _authService.updatePassword(newPassword);

              if (mounted) {
                setState(() {
                  _isLoading = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Password updated' : 'Failed to update password'),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = (_user != null && _user!['firstName'] != null)
        ? '${_user!['firstName']} ${_user!['lastName'] ?? ''}'
        : 'User';
    final email = (_user != null && _user!['email'] != null)
        ? _user!['email']
        : 'email@example.com';

    return Scaffold(
      appBar: AppBar(title: Text('Profile'), backgroundColor: Color(0xFF1565C0)),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            child: Column(
              children: [
                ProfileHeader(name: name, email: email),
                SizedBox(height: 12),
                ProfileTile(
                  icon: Icons.edit,
                  title: 'Edit your profile',
                  subtitle: 'Change your name and phone',
                  onTap: _showEditProfileDialog,
                ),
                ProfileTile(
                  icon: Icons.email,
                  title: 'Change Email',
                  subtitle: 'Update your email address',
                  onTap: _showChangeEmailDialog,
                ),
                ProfileTile(
                  icon: Icons.lock,
                  title: 'Change Password',
                  subtitle: 'Update your security credentials',
                  onTap: _showChangePasswordDialog,
                ),
                ProfileTile(
                  icon: Icons.book_online,
                  title: 'My bookings',
                  subtitle: 'View and manage',
                  onTap: () {
                    Navigator.pushNamed(context, '/mybookings');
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
                  onTap: () async {
                    await _authService.clearToken();
                    if (mounted) {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        '/welcome', 
                        (route) => false
                      );
                    }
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
              // Already on profile
              break;
          }
        },
      ),
    );
  }
}
