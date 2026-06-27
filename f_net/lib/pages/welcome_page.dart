import 'package:flutter/material.dart';
import '../theme/app_style.dart';
import 'login_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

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

  Widget logoWidget() {
    return Container(
      width: 150,
      height: 150,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppStyle.cyan.withOpacity(0.20),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: AppStyle.purple.withOpacity(0.16),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.asset(
          'assets/images/logofnet.png',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              decoration: BoxDecoration(
                gradient: AppStyle.mainGradient,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.sports_esports_rounded,
                color: Colors.white,
                size: 56,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget priceItem({
    required String title,
    required String price,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: AppStyle.softCard(
        color: color.withOpacity(0.10),
        borderColor: color.withOpacity(0.22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.16),
            child: Icon(
              icon,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  softWrap: true,
                  style: const TextStyle(
                    color: AppStyle.text,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  softWrap: true,
                  style: const TextStyle(
                    color: AppStyle.muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: color.withOpacity(0.25),
                    ),
                  ),
                  child: Text(
                    price,
                    softWrap: true,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void showPricelistDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppStyle.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.receipt_long_rounded,
                color: AppStyle.cyan,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Pricelist F-NET',
                  style: TextStyle(
                    color: AppStyle.text,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  priceItem(
                    title: 'Reguler',
                    price: 'Rp 4.000 / jam',
                    description:
                        'Cocok untuk browsing, tugas, dan game ringan.',
                    icon: Icons.computer_rounded,
                    color: AppStyle.cyan,
                  ),
                  priceItem(
                    title: 'VIP',
                    price: 'Rp 6.000 / jam',
                    description:
                        'Lebih nyaman untuk game online dan mabar.',
                    icon: Icons.workspace_premium_rounded,
                    color: AppStyle.purple,
                  ),
                  priceItem(
                    title: 'SVIP',
                    price: 'Rp 10.000 / jam',
                    description:
                        'Performa terbaik untuk gaming lebih lancar.',
                    icon: Icons.star_rounded,
                    color: AppStyle.orange,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Harga dapat berubah sesuai kebijakan warnet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppStyle.muted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  Widget pricelistButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        onPressed: () {
          showPricelistDialog(context);
        },
        icon: const Icon(
          Icons.receipt_long_rounded,
          color: AppStyle.cyan,
        ),
        label: const Text(
          'Lihat Pricelist',
          style: TextStyle(
            color: AppStyle.cyan,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: AppStyle.cyan.withOpacity(0.08),
          side: BorderSide(
            color: AppStyle.cyan.withOpacity(0.45),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }

  Widget featureItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppStyle.softCard(
        color: AppStyle.card.withOpacity(0.88),
        borderColor: color.withOpacity(0.18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.14),
            child: Icon(
              icon,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppStyle.text,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppStyle.muted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget startButton(BuildContext context) {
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
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const LoginPage(),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Login/Daftar',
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
              size: 220,
              color: AppStyle.cyan,
            ),
          ),
          Positioned(
            bottom: -80,
            right: -70,
            child: neonCircle(
              size: 230,
              color: AppStyle.purple,
            ),
          ),
          Positioned(
            top: 160,
            right: 28,
            child: Icon(
              Icons.bolt_rounded,
              color: Colors.white.withOpacity(0.08),
              size: 95,
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    logoWidget(),
                    const SizedBox(height: 8),
                    const Text(
                      'Selamat Datang',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppStyle.text,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'di Warnet Gaming F-NET',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppStyle.muted,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 26),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: AppStyle.cardDecoration(
                        borderColor: AppStyle.cyan.withOpacity(0.20),
                        glowColor: AppStyle.cyan,
                      ),
                      child: const Text(
                        'Nikmati pengalaman bermain yang nyaman, cepat, dan murah.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppStyle.muted,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    pricelistButton(context),
                    const SizedBox(height: 18),
                    featureItem(
                      icon: Icons.computer_rounded,
                      title: 'Daftar PC Real-Time',
                      subtitle:
                          'Anda bisa lihat komputer yang tersedia atau sedang dipakai.',
                      color: AppStyle.cyan,
                    ),
                    const SizedBox(height: 12),
                    featureItem(
                      icon: Icons.event_available_rounded,
                      title: 'Booking PC',
                      subtitle: 'Anda bisa booking PC dengan mudah.',
                      color: AppStyle.orange,
                    ),
                    const SizedBox(height: 26),
                    startButton(context),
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