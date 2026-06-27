import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_style.dart';
import 'home_page.dart';
import 'member_home_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;
  bool isPasswordHidden = true;

  Future<void> login() async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      showMessage('Username dan password wajib diisi.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    final user = await ApiService.loginUser(
      username: username,
      password: password,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (user == null) {
      showMessage('Username atau password salah.');
      return;
    }

    final role = user['role']?.toString().toLowerCase() ?? 'member';

    if (role == 'admin' || role == 'operator') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomePage(
            userName: user['name'].toString(),
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MemberHomePage(
            user: user,
          ),
        ),
      );
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  InputDecoration inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: Colors.white70),
      hintStyle: const TextStyle(color: Colors.white38),
      prefixIcon: Icon(
        icon,
        color: AppStyle.cyan,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppStyle.field,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: Colors.white.withOpacity(0.10),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(
          color: AppStyle.cyan,
          width: 1.6,
        ),
      ),
    );
  }

  Widget neonCircle({
    required double size,
    required Color color,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.35),
            blurRadius: 60,
            spreadRadius: 12,
          ),
        ],
      ),
    );
  }

  Widget logoSection() {
    return Column(
      children: [
        Container(
          width: 150,
          height: 150,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: AppStyle.cyan.withOpacity(0.22),
                blurRadius: 35,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: AppStyle.purple.withOpacity(0.18),
                blurRadius: 35,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Image.asset(
              'assets/images/logofnet.png',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: AppStyle.mainGradient,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Icon(
                    Icons.sports_esports_rounded,
                    color: Colors.white,
                    size: 80,
                  ),
                );
              },
            ),
          ),
        ),
        
      ],
    );
  }

  Widget gradientButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppStyle.mainGradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppStyle.cyan.withOpacity(0.32),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : login,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Masuk',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 10),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget loginCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: AppStyle.cardDecoration(
        borderColor: Colors.white.withOpacity(0.10),
        glowColor: AppStyle.cyan,
      ),
      child: Column(
        children: [
          TextField(
            controller: usernameController,
            style: const TextStyle(color: AppStyle.text),
            decoration: inputDecoration(
              label: 'Username',
              hint: 'Masukkan username',
              icon: Icons.person_outline_rounded,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: passwordController,
            obscureText: isPasswordHidden,
            style: const TextStyle(color: AppStyle.text),
            decoration: inputDecoration(
              label: 'Password',
              hint: 'Masukkan password',
              icon: Icons.lock_outline_rounded,
              suffixIcon: IconButton(
                icon: Icon(
                  isPasswordHidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.white70,
                ),
                onPressed: () {
                  setState(() {
                    isPasswordHidden = !isPasswordHidden;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          gradientButton(),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Divider(
                  color: Colors.white.withOpacity(0.14),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'atau',
                  style: TextStyle(color: Colors.white38),
                ),
              ),
              Expanded(
                child: Divider(
                  color: Colors.white.withOpacity(0.14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RegisterPage(),
                ),
              );
            },
            icon: const Icon(
              Icons.person_add_alt_1_rounded,
              color: AppStyle.cyan,
            ),
            label: const Text(
              'Daftar Member',
              style: TextStyle(
                color: AppStyle.cyan,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget bottomInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: AppStyle.softCard(
        color: Colors.white.withOpacity(0.06),
        borderColor: Colors.white.withOpacity(0.08),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.verified_user_outlined,
            color: AppStyle.cyan,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Aman, cepat, dan siap digunakan untuk billing warnet gaming.',
              style: TextStyle(
                color: Colors.white60,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.bg,
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: AppStyle.pageGradient(),
            ),
          ),
          Positioned(
            top: -70,
            left: -70,
            child: neonCircle(
              size: 210,
              color: AppStyle.cyan,
            ),
          ),
          Positioned(
            bottom: -75,
            right: -65,
            child: neonCircle(
              size: 220,
              color: AppStyle.purple,
            ),
          ),
          Positioned(
            top: 170,
            right: 26,
            child: Icon(
              Icons.bolt_rounded,
              color: Colors.white.withOpacity(0.08),
              size: 92,
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    logoSection(),
                    const SizedBox(height: 20),
                    loginCard(),
                    const SizedBox(height: 22),
                    bottomInfo(),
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