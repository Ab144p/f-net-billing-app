import 'dart:async';

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_style.dart';
import 'billing_history_page.dart';
import 'booking_request_page.dart';
import '../pages/welcome_page.dart';
import '../pages/admin_setting_page.dart';

class HomePage extends StatefulWidget {
  final String userName;

  const HomePage({
    super.key,
    required this.userName,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController durasiController = TextEditingController();

  List<Map<String, dynamic>> computers = [];
  List<Map<String, dynamic>> members = [];
  List<Map<String, dynamic>> pendingBookings = [];

  final Set<String> seenBookingKeys = {};

  bool isLoading = true;
  bool isAutoRefreshing = false;
  int autoRefreshSecond = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    loadComputers();

    timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (!mounted) return;

      setState(() {});
      autoRefreshSecond++;

      if (autoRefreshSecond >= 5 && !isAutoRefreshing) {
        autoRefreshSecond = 0;
        isAutoRefreshing = true;
        await loadComputers();
        isAutoRefreshing = false;
      }
    });
  }

  int getIntValue(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  double getDoubleValue(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  DateTime? parseDateTime(String? value) {
    if (value == null || value.isEmpty) return null;

    try {
      return DateTime.parse(value.replaceFirst(' ', 'T'));
    } catch (_) {
      return null;
    }
  }

  String getBookingKey(Map<String, dynamic> booking) {
    final id = getIntValue(booking['id']);

    if (id > 0) {
      return id.toString();
    }

    return '${booking['nomorKomputer']}_${booking['namaMember']}_${booking['tanggal']}_${booking['status']}';
  }

  Future<void> loadComputers() async {
    try {
      final computerData = await ApiService.getComputers();
      final memberData = await ApiService.getMembers();
      final activeSessions = await ApiService.getActiveSessions();
      final bookingData = await ApiService.getAllBookings();

      final waitingBookings = bookingData.where((booking) {
        return booking['status']?.toString() == 'Menunggu';
      }).toList();

      final mergedComputers = computerData.map((computer) {
        final computerId = getIntValue(computer['id']);
        final data = Map<String, dynamic>.from(computer);

        final sessionList = activeSessions.where((session) {
          return getIntValue(session['computerId']) == computerId;
        }).toList();

        if (sessionList.isNotEmpty) {
          final session = sessionList.first;

          data['status'] = 'Dipakai';
          data['sessionId'] = session['id'];
          data['bookingId'] = session['bookingId'];
          data['userId'] = session['userId'];
          data['namaPelanggan'] = session['namaPelanggan'];
          data['startTime'] = session['startTime'];
          data['durasiPaketMenit'] = session['durasiPaketMenit'];
        }

        return data;
      }).toList();

      if (!mounted) return;

      setState(() {
        computers = mergedComputers;
        members = memberData;
        pendingBookings = waitingBookings;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage('Gagal memuat data.');
    }
  }

  String formatRupiah(dynamic value) {
    final number = getDoubleValue(value).round();
    final text = number.toString();

    final buffer = StringBuffer();
    int counter = 0;

    for (int i = text.length - 1; i >= 0; i--) {
      counter++;
      buffer.write(text[i]);

      if (counter == 3 && i != 0) {
        buffer.write('.');
        counter = 0;
      }
    }

    return 'Rp ${buffer.toString().split('').reversed.join()}';
  }

  String formatDurasi(String? startTimeText) {
    final startTime = parseDateTime(startTimeText);

    if (startTime == null) return '00:00:00';

    final duration = DateTime.now().difference(startTime);

    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');

    return '$hours:$minutes:$seconds';
  }

  String formatSisaWaktu({
    required String? startTimeText,
    required int durasiPaketMenit,
  }) {
    final startTime = parseDateTime(startTimeText);

    if (startTime == null || durasiPaketMenit <= 0) {
      return '00:00:00';
    }

    final endTime = startTime.add(Duration(minutes: durasiPaketMenit));
    final remaining = endTime.difference(DateTime.now());

    if (remaining.isNegative) return 'Habis';

    final hours = remaining.inHours.toString().padLeft(2, '0');
    final minutes = (remaining.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (remaining.inSeconds % 60).toString().padLeft(2, '0');

    return '$hours:$minutes:$seconds';
  }

  String formatEstimasiHarga({
    required int durasiPaketMenit,
    required double hargaPerJam,
  }) {
    final total = (hargaPerJam / 60) * durasiPaketMenit;
    return formatRupiah(total);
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

  Future<void> logout() async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: AppStyle.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text(
          'Konfirmasi Logout',
          style: TextStyle(
            color: AppStyle.text,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: const Text(
          'Apakah kamu yakin ingin Logout?',
          style: TextStyle(
            color: AppStyle.muted,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppStyle.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Logout'),
          ),
        ],
      );
    },
  );

  if (confirm != true) return;
  if (!mounted) return;

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (_) => const WelcomePage(),
    ),
    (route) => false,
  );
}

  Future<void> openBookingRequestPage() async {
    setState(() {
      for (final booking in pendingBookings) {
        seenBookingKeys.add(getBookingKey(booking));
      }
    });

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BookingRequestPage()),
    );

    await loadComputers();
  }

  Future<void> showStartBillingDialog(Map<String, dynamic> computer) async {
    if (members.isEmpty) {
      showMessage('Belum ada member.');
      return;
    }

    if (computer['status'].toString() != 'Tersedia') {
      showMessage('PC sedang dipakai.');
      return;
    }

    durasiController.clear();

    bool isSaving = false;
    int selectedMemberId = getIntValue(members.first['id']);

    await showDialog(
      context: context,
      barrierDismissible: !isSaving,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppStyle.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Text(
                'Mulai ${computer['nomor']}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    infoRow('Kategori', computer['kategori'].toString()),
                    infoRow(
                      'Harga',
                      '${formatRupiah(computer['hargaPerJam'])} / jam',
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: selectedMemberId,
                      isExpanded: true,
                      dropdownColor: AppStyle.card,
                      decoration: const InputDecoration(
                        labelText: 'Member',
                        prefixIcon: Icon(Icons.person),
                      ),
                      selectedItemBuilder: (context) {
                        return members.map((member) {
                          return Text(
                            member['name']?.toString() ?? '-',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          );
                        }).toList();
                      },
                      items: members.map((member) {
                        final id = getIntValue(member['id']);
                        final name = member['name']?.toString() ?? '-';

                        return DropdownMenuItem<int>(
                          value: id,
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: isSaving
                          ? null
                          : (value) {
                              if (value != null) {
                                setDialogState(() {
                                  selectedMemberId = value;
                                });
                              }
                            },
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: durasiController,
                      enabled: !isSaving,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Durasi Jam',
                        hintText: '',
                        prefixIcon: Icon(Icons.timer),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () {
                          Navigator.pop(dialogContext);
                        },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final durasiJam = int.tryParse(
                            durasiController.text.trim(),
                          );

                          if (durasiJam == null || durasiJam <= 0) {
                            showMessage('Durasi wajib angka.');
                            return;
                          }

                          final selectedMember = members.firstWhere(
                            (member) =>
                                getIntValue(member['id']) == selectedMemberId,
                            orElse: () => members.first,
                          );

                          final namaMember =
                              selectedMember['name']?.toString() ?? '-';

                          setDialogState(() {
                            isSaving = true;
                          });

                          final result = await ApiService.startBilling(
                            bookingId: null,
                            userId: selectedMemberId,
                            computerId: getIntValue(computer['id']),
                            nomorKomputer: computer['nomor'].toString(),
                            kategori: computer['kategori'].toString(),
                            namaMember: namaMember,
                            durasiJam: durasiJam,
                          );

                          if (!mounted) return;

                          if (result['success'] == true) {
                            Navigator.pop(dialogContext);
                            await loadComputers();
                            showMessage('Billing dimulai.');
                          } else {
                            setDialogState(() {
                              isSaving = false;
                            });

                            showMessage(
                              result['message']?.toString() ??
                                  'Gagal mulai billing.',
                            );
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Mulai'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> showStopBillingDialog(Map<String, dynamic> computer) async {
    final sessionId = getIntValue(computer['sessionId']);

    if (sessionId <= 0) {
      await loadComputers();
      showMessage('Sesi sudah habis. PC sudah dikembalikan tersedia.');
      return;
    }

    final hargaPerJam = getDoubleValue(computer['hargaPerJam']);
    final durasiPaketMenit = getIntValue(computer['durasiPaketMenit']);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppStyle.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text('Stop ${computer['nomor']}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              infoRow('Member', computer['namaPelanggan']?.toString() ?? '-'),
              infoRow('Kategori', computer['kategori'].toString()),
              infoRow('Berjalan', formatDurasi(computer['startTime'])),
              infoRow(
                'Sisa',
                formatSisaWaktu(
                  startTimeText: computer['startTime'],
                  durasiPaketMenit: durasiPaketMenit,
                ),
              ),
              infoRow(
                'Harga',
                formatEstimasiHarga(
                  durasiPaketMenit: durasiPaketMenit,
                  hargaPerJam: hargaPerJam,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Stop'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      final result = await ApiService.stopBilling(
        sessionId: sessionId,
        computerId: getIntValue(computer['id']),
        hargaPerJam: hargaPerJam,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        await loadComputers();

        final data = Map<String, dynamic>.from(result['data'] ?? {});

        showDialog(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              backgroundColor: AppStyle.card,
              title: const Text('Billing Selesai'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  infoRow('PC', computer['nomor'].toString()),
                  infoRow(
                    'Member',
                    computer['namaPelanggan']?.toString() ?? '-',
                  ),
                  infoRow(
                    'Durasi',
                    '${getIntValue(data['durasiMenit'])} menit',
                  ),
                  infoRow('Total', formatRupiah(data['totalHarga'])),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      } else {
        showMessage(result['message']?.toString() ?? 'Gagal stop billing.');
      }
    }
  }

  Widget infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppStyle.muted),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppStyle.text,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget statBox({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: AppStyle.softCard(
          color: color.withOpacity(0.12),
          borderColor: color.withOpacity(0.20),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppStyle.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget computerCard(Map<String, dynamic> computer) {
    final kategori = computer['kategori'].toString();
    final status = computer['status'].toString();
    final isUsed = status == 'Dipakai';
    final isAvailable = status == 'Tersedia';
    final hargaPerJam = getDoubleValue(computer['hargaPerJam']);
    final durasiPaketMenit = getIntValue(computer['durasiPaketMenit']);
    final statusColor = AppStyle.statusColor(status);
    final kategoriColor = AppStyle.kategoriColor(kategori);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: AppStyle.softCard(
        color: isUsed
            ? AppStyle.orange.withOpacity(0.12)
            : AppStyle.card.withOpacity(0.88),
        borderColor: statusColor.withOpacity(0.22),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () async {
          if (isUsed) {
            final sessionId = getIntValue(computer['sessionId']);

            if (sessionId <= 0) {
              await loadComputers();
              showMessage('Sesi sudah habis. PC sudah tersedia kembali.');
              return;
            }

            showStopBillingDialog(computer);
          } else if (isAvailable) {
            showStartBillingDialog(computer);
          } else {
            showMessage('PC sedang maintenance.');
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: kategoriColor.withOpacity(0.16),
                child: Icon(
                  Icons.desktop_windows_rounded,
                  color: kategoriColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      computer['nomor'].toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppStyle.text,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${formatRupiah(hargaPerJam)} / jam',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppStyle.muted,
                        fontSize: 13,
                      ),
                    ),
                    if (isUsed) ...[
                      const SizedBox(height: 3),
                      Text(
                        computer['namaPelanggan']?.toString() ?? '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        formatSisaWaktu(
                          startTimeText: computer['startTime']?.toString(),
                          durasiPaketMenit: durasiPaketMenit,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppStyle.orange,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildKategoriPc({
    required String kategori,
    required List<Map<String, dynamic>> data,
  }) {
    final color = AppStyle.kategoriColor(kategori);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: AppStyle.cardDecoration(
        borderColor: color.withOpacity(0.18),
        glowColor: color,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: color.withOpacity(0.08),
        ),
        child: ExpansionTile(
          initiallyExpanded: true,
          iconColor: color,
          collapsedIconColor: color,
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(0.14),
            child: Icon(
              AppStyle.kategoriIcon(kategori),
              color: color,
            ),
          ),
          title: Text(
            '$kategori (${data.length} PC)',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          children: data.isEmpty
              ? const [
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Tidak ada PC.',
                      style: TextStyle(color: AppStyle.muted),
                    ),
                  ),
                ]
              : data.map(computerCard).toList(),
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: AppStyle.text,
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget bookingAppBarButton() {
    final newBookingCount = pendingBookings.where((booking) {
      return !seenBookingKeys.contains(getBookingKey(booking));
    }).length;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Permintaan Booking',
          onPressed: openBookingRequestPage,
          icon: const Icon(Icons.event_note_rounded),
        ),
        if (newBookingCount > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: AppStyle.red,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                newBookingCount > 99 ? '99+' : newBookingCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    durasiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usedCount = computers.where((pc) => pc['status'] == 'Dipakai').length;
    final availableCount =
        computers.where((pc) => pc['status'] == 'Tersedia').length;

    final reguler = computers
        .where((pc) => pc['kategori'].toString() == 'Reguler')
        .toList();

    final vip = computers
        .where((pc) => pc['kategori'].toString() == 'VIP')
        .toList();

    final svip = computers
        .where((pc) => pc['kategori'].toString() == 'SVIP')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('F-Net Billing'),
        actions: [
          IconButton(
  tooltip: 'Setting Admin',
  onPressed: () async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminSettingPage()),
    );
    await loadComputers();
  },
  icon: const Icon(Icons.settings_rounded),
),
          bookingAppBarButton(),
          IconButton(
            tooltip: 'Riwayat',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BillingHistoryPage()),
              );
            },
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Container(
        decoration: AppStyle.pageGradient(),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: loadComputers,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: AppStyle.cardDecoration(
                        borderColor: AppStyle.cyan.withOpacity(0.25),
                        glowColor: AppStyle.cyan,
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
                              Icons.admin_panel_settings_rounded,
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
                                  'Operator',
                                  style: TextStyle(color: AppStyle.muted),
                                ),
                                Text(
                                  widget.userName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppStyle.text,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        statBox(
                          title: 'Tersedia',
                          value: '$availableCount PC',
                          color: AppStyle.green,
                          icon: Icons.check_circle_rounded,
                        ),
                        const SizedBox(width: 12),
                        statBox(
                          title: 'Dipakai',
                          value: '$usedCount PC',
                          color: AppStyle.orange,
                          icon: Icons.timer_rounded,
                        ),
                      ],
                    ),
                    sectionTitle('Daftar PC'),
                    buildKategoriPc(kategori: 'Reguler', data: reguler),
                    buildKategoriPc(kategori: 'VIP', data: vip),
                    buildKategoriPc(kategori: 'SVIP', data: svip),
                  ],
                ),
              ),
      ),
    );
  }
}