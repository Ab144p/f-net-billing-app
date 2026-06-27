import 'package:flutter/material.dart';
import '../theme/app_style.dart';
import 'computer_page.dart';
import 'member_page.dart';

class AdminSettingPage extends StatelessWidget {
  const AdminSettingPage({super.key});

  Future<void> openPage(BuildContext context, Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  Widget settingCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required Widget page,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () {
        openPage(context, page);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: AppStyle.softCard(
          color: AppStyle.card.withOpacity(0.92),
          borderColor: color.withOpacity(0.22),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: color.withOpacity(0.14),
              child: Icon(
                icon,
                color: color,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppStyle.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppStyle.muted,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.bg,
      appBar: AppBar(
        title: const Text('Admin Setting'),
      ),
      body: Container(
        decoration: AppStyle.pageGradient(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            settingCard(
              context: context,
              title: 'Data Komputer',
              icon: Icons.desktop_windows_rounded,
              color: AppStyle.cyan,
              page: const ComputerPage(),
            ),
            settingCard(
              context: context,
              title: 'Data Member',
              icon: Icons.people_alt_rounded,
              color: AppStyle.purple,
              page: const MemberPage(),
            ),
          ],
        ),
      ),
    );
  }
}