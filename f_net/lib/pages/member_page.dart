import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_style.dart';

class MemberPage extends StatefulWidget {
  const MemberPage({super.key});

  @override
  State<MemberPage> createState() => _MemberPageState();
}

class _MemberPageState extends State<MemberPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  List<Map<String, dynamic>> members = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadMembers();
  }

  int getIntValue(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  Future<void> loadMembers() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    final data = await ApiService.getMembers();

    if (!mounted) return;

    setState(() {
      members = data;
      isLoading = false;
    });
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void clearForm() {
    nameController.clear();
    usernameController.clear();
    passwordController.clear();
    phoneController.clear();
  }

  Future<void> showMemberDialog({
    Map<String, dynamic>? member,
  }) async {
    final isEdit = member != null;

    if (isEdit) {
      nameController.text = member['name']?.toString() ?? '';
      usernameController.text = member['username']?.toString() ?? '';
      passwordController.clear();
      phoneController.text = member['phone']?.toString() ?? '';
    } else {
      clearForm();
    }

    bool dialogSaving = false;

    await showDialog(
      context: context,
      barrierDismissible: !dialogSaving,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppStyle.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Text(
                isEdit ? 'Edit Member' : 'Tambah Member',
                style: const TextStyle(
                  color: AppStyle.text,
                  fontWeight: FontWeight.w900,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      enabled: !dialogSaving,
                      style: const TextStyle(color: AppStyle.text),
                      decoration: const InputDecoration(
                        labelText: 'Nama Member',
                        hintText: 'Contoh: Fauzan',
                        prefixIcon: Icon(Icons.person_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: usernameController,
                      enabled: !dialogSaving,
                      style: const TextStyle(color: AppStyle.text),
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        hintText: 'Contoh: fauzan01',
                        prefixIcon: Icon(Icons.account_circle_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: passwordController,
                      enabled: !dialogSaving,
                      obscureText: true,
                      style: const TextStyle(color: AppStyle.text),
                      decoration: InputDecoration(
                        labelText:
                            isEdit ? 'Password Baru (Opsional)' : 'Password',
                        hintText: isEdit
                            ? 'Kosongkan jika tidak diganti'
                            : 'Contoh: 12345',
                        prefixIcon: const Icon(Icons.lock_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: phoneController,
                      enabled: !dialogSaving,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(color: AppStyle.text),
                      decoration: const InputDecoration(
                        labelText: 'No HP',
                        hintText: 'Contoh: 081234567890',
                        prefixIcon: Icon(Icons.phone_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: dialogSaving
                      ? null
                      : () {
                          Navigator.pop(dialogContext);
                        },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: dialogSaving
                      ? null
                      : () async {
                          final name = nameController.text.trim();
                          final username = usernameController.text.trim();
                          final password = passwordController.text.trim();
                          final phone = phoneController.text.trim();

                          if (name.isEmpty ||
                              username.isEmpty ||
                              phone.isEmpty) {
                            showMessage(
                              'Nama, username, dan no HP wajib diisi.',
                            );
                            return;
                          }

                          if (!isEdit && password.isEmpty) {
                            showMessage('Password wajib diisi.');
                            return;
                          }

                          setDialogState(() {
                            dialogSaving = true;
                          });

                          String message;

                          if (isEdit) {
                            message = await ApiService.updateMember(
                              id: getIntValue(member['id']),
                              name: name,
                              username: username,
                              password: password,
                              phone: phone,
                            );
                          } else {
                            message = await ApiService.addMember(
                              name: name,
                              username: username,
                              password: password,
                              phone: phone,
                            );
                          }

                          if (!mounted) return;

                          Navigator.pop(dialogContext);
                          showMessage(message);
                          await loadMembers();
                        },
                  child: dialogSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEdit ? 'Update' : 'Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> deleteMember(Map<String, dynamic> member) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppStyle.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Hapus Member',
            style: TextStyle(
              color: AppStyle.text,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Text(
            'Yakin ingin menghapus member ${member['name']}?',
            style: const TextStyle(
              color: AppStyle.muted,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppStyle.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      final message = await ApiService.deleteMember(
        id: getIntValue(member['id']),
      );

      showMessage(message);
      await loadMembers();
    }
  }

  Widget memberCard(Map<String, dynamic> member) {
    final name = member['name']?.toString() ?? '-';
    final username = member['username']?.toString() ?? '-';
    final phone = member['phone']?.toString() ?? '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppStyle.softCard(
        color: AppStyle.card.withOpacity(0.92),
        borderColor: AppStyle.purple.withOpacity(0.20),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: AppStyle.purple.withOpacity(0.14),
          child: const Icon(
            Icons.person_rounded,
            color: AppStyle.purple,
          ),
        ),
        title: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppStyle.text,
            fontWeight: FontWeight.w900,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '@$username',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppStyle.muted,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                phone,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppStyle.muted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        trailing: PopupMenuButton<String>(
          color: AppStyle.card,
          iconColor: AppStyle.text,
          onSelected: (value) {
            if (value == 'edit') {
              showMemberDialog(member: member);
            } else if (value == 'delete') {
              deleteMember(member);
            }
          },
          itemBuilder: (context) {
            return const [
              PopupMenuItem(
                value: 'edit',
                child: Text(
                  'Edit',
                  style: TextStyle(color: AppStyle.text),
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  'Hapus',
                  style: TextStyle(color: AppStyle.red),
                ),
              ),
            ];
          },
        ),
      ),
    );
  }

  Widget headerCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppStyle.cardDecoration(
        borderColor: AppStyle.purple.withOpacity(0.22),
        glowColor: AppStyle.purple,
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              gradient: AppStyle.mainGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.people_alt_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Setting',
                  style: TextStyle(color: AppStyle.muted),
                ),
                const Text(
                  'Data Member',
                  style: TextStyle(
                    color: AppStyle.text,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${members.length} member terdaftar',
                  style: const TextStyle(color: AppStyle.purple),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: AppStyle.cardDecoration(
        glowColor: AppStyle.purple,
      ),
      child: const Text(
        'Belum ada data member.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppStyle.muted,
          fontSize: 16,
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.bg,
      appBar: AppBar(
        title: const Text('Data Member'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppStyle.purple,
        foregroundColor: Colors.white,
        onPressed: () => showMemberDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: Container(
        decoration: AppStyle.pageGradient(),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: loadMembers,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    headerCard(),
                    const SizedBox(height: 18),
                    if (members.isEmpty)
                      emptyCard()
                    else
                      ...members.map(memberCard),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
      ),
    );
  }
}