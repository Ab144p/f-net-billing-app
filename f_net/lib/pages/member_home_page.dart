import 'dart:async';

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_style.dart';
import '../pages/welcome_page.dart';

class MemberHomePage extends StatefulWidget {
  final Map<String, dynamic> user;

  const MemberHomePage({
    super.key,
    required this.user,
  });

  @override
  State<MemberHomePage> createState() => _MemberHomePageState();
}

class _MemberHomePageState extends State<MemberHomePage> {
  final TextEditingController durasiController = TextEditingController();

  List<Map<String, dynamic>> computers = [];
  List<Map<String, dynamic>> bookings = [];

  bool isLoading = true;
  bool isAutoRefreshing = false;
  int autoRefreshSecond = 0;

  int seenBookingCount = 0;

  DateTime lastDataLoadTime = DateTime.now();
  Timer? timer;

  @override
  void initState() {
    super.initState();
    loadData();

    timer = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (!mounted) return;

      setState(() {});

      autoRefreshSecond++;

      if (autoRefreshSecond >= 5 && !isAutoRefreshing) {
        autoRefreshSecond = 0;
        isAutoRefreshing = true;

        await loadData();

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
    if (value == null || value.isEmpty || value == 'null') return null;

    try {
      return DateTime.parse(value.replaceFirst(' ', 'T'));
    } catch (_) {
      return null;
    }
  }

  Future<void> loadData() async {
    try {
      final computerData = await ApiService.getComputers();
      final bookingData = await ApiService.getMemberBookings(
        userId: getIntValue(widget.user['id']),
      );
      final sessionData = await ApiService.getActiveSessions();

      final mergedComputers = computerData.map((computer) {
        final computerId = getIntValue(computer['id']);
        final data = Map<String, dynamic>.from(computer);

        final sessionList = sessionData.where((session) {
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
          data['durasiMenit'] = session['durasiMenit'];
          data['sisaDetik'] = session['sisaDetik'];
        } else {
          data['sessionId'] = 0;
          data['bookingId'] = 0;
          data['userId'] = 0;
          data['namaPelanggan'] = '-';
          data['startTime'] = null;
          data['durasiPaketMenit'] = 0;
          data['durasiMenit'] = 0;
          data['sisaDetik'] = 0;
        }

        return data;
      }).toList();

      if (!mounted) return;

      setState(() {
        computers = mergedComputers;
        bookings = bookingData;

        if (seenBookingCount > bookingData.length) {
          seenBookingCount = bookingData.length;
        }

        lastDataLoadTime = DateTime.now();
        isLoading = false;
      });
    } catch (e) {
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

  String formatDetik(int totalDetik) {
    if (totalDetik <= 0) return '00:00:00';

    final hours = (totalDetik ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalDetik % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalDetik % 60).toString().padLeft(2, '0');

    return '$hours:$minutes:$seconds';
  }

  String formatSisaWaktu({
    required String? startTimeText,
    required int durasiPaketMenit,
    required int sisaDetik,
  }) {
    if (sisaDetik > 0) {
      final elapsedAfterLoad =
          DateTime.now().difference(lastDataLoadTime).inSeconds;
      final realRemaining = sisaDetik - elapsedAfterLoad;

      return formatDetik(realRemaining);
    }

    final startTime = parseDateTime(startTimeText);

    if (startTime == null || durasiPaketMenit <= 0) {
      return '00:00:00';
    }

    final endTime = startTime.add(Duration(minutes: durasiPaketMenit));
    final remaining = endTime.difference(DateTime.now());

    if (remaining.isNegative) return '00:00:00';

    return formatDetik(remaining.inSeconds);
  }

  Color getStatusColor(String status) {
    return AppStyle.statusColor(status);
  }

  Color getKategoriColor(String kategori) {
    return AppStyle.kategoriColor(kategori);
  }

  IconData getKategoriIcon(String kategori) {
    return AppStyle.kategoriIcon(kategori);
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

  Future<void> showBookingDialog(Map<String, dynamic> computer) async {
    if (computer['status'].toString() != 'Tersedia') {
      showMessage('PC tidak tersedia untuk dibooking.');
      return;
    }

    durasiController.clear();
    bool isSaving = false;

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
                'Booking ${computer['nomor']}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppStyle.text,
                  fontWeight: FontWeight.bold,
                ),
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
                    const SizedBox(height: 14),
                    TextField(
                      controller: durasiController,
                      enabled: !isSaving,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: AppStyle.text),
                      decoration: const InputDecoration(
                        labelText: 'Durasi Jam',
                        
                        prefixIcon: Icon(Icons.timer_rounded),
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
                          final durasiJam =
                              int.tryParse(durasiController.text.trim());

                          if (durasiJam == null || durasiJam <= 0) {
                            showMessage('Durasi wajib angka.');
                            return;
                          }

                          setDialogState(() {
                            isSaving = true;
                          });

                          final result = await ApiService.createBooking(
                            userId: getIntValue(widget.user['id']),
                            namaMember: widget.user['name'].toString(),
                            computerId: getIntValue(computer['id']),
                            nomorKomputer: computer['nomor'].toString(),
                            kategori: computer['kategori'].toString(),
                            durasiJam: durasiJam,
                            hargaPerJam: getDoubleValue(
                              computer['hargaPerJam'],
                            ),
                          );

                          if (!mounted) return;

                          setDialogState(() {
                            isSaving = false;
                          });

                          Navigator.pop(dialogContext);
                          showMessage(result);
                          await loadData();
                        },
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Booking'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void showBookingSayaSheet() {
    setState(() {
      seenBookingCount = bookings.length;
    });

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Container(
            height: MediaQuery.of(sheetContext).size.height * 0.75,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: AppStyle.bg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.10),
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 46,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppStyle.orange.withOpacity(0.14),
                      child: const Icon(
                        Icons.event_note_rounded,
                        color: AppStyle.orange,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Booking Saya (${bookings.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppStyle.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: bookings.isEmpty
                      ? Center(
                          child: emptyBookingCard(),
                        )
                      : ListView(
                          children: bookings.map(bookingCard).toList(),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget profileCard() {
    final name = widget.user['name']?.toString() ?? '-';
    final username = widget.user['username']?.toString() ?? '-';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppStyle.cardDecoration(
        borderColor: AppStyle.cyan.withOpacity(0.22),
        glowColor: AppStyle.cyan,
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              gradient: AppStyle.mainGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Member',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppStyle.muted),
                ),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppStyle.text,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '@$username',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppStyle.muted),
                ),
              ],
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

  Widget infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 78,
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

  Widget bookingCard(Map<String, dynamic> booking) {
    final status = booking['status']?.toString() ?? '-';
    final statusColor = getStatusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: AppStyle.softCard(
        color: AppStyle.card.withOpacity(0.92),
        borderColor: statusColor.withOpacity(0.22),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: statusColor.withOpacity(0.14),
                child: Icon(
                  Icons.event_note_rounded,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${booking['nomorKomputer']} - ${booking['kategori']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppStyle.text,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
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
          const SizedBox(height: 12),
          infoRow('Durasi', '${booking['durasiJam']} jam'),
          infoRow('Total', formatRupiah(booking['totalHarga'])),
          infoRow('Tanggal', booking['tanggal']?.toString() ?? '-'),
        ],
      ),
    );
  }

  Widget emptyBookingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: AppStyle.cardDecoration(
        borderColor: Colors.white.withOpacity(0.10),
        glowColor: AppStyle.purple,
      ),
      child: const Text(
        'Belum ada booking.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppStyle.muted,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget computerCard(Map<String, dynamic> computer) {
    final kategori = computer['kategori'].toString();
    final status = computer['status'].toString();
    final isAvailable = status == 'Tersedia';
    final isUsed = status == 'Dipakai';

    final statusColor = getStatusColor(status);
    final kategoriColor = getKategoriColor(kategori);

    final durasiPaketMenit = getIntValue(computer['durasiPaketMenit']);
    final sisaDetik = getIntValue(computer['sisaDetik']);

    final sisaWaktu = formatSisaWaktu(
      startTimeText: computer['startTime']?.toString(),
      durasiPaketMenit: durasiPaketMenit,
      sisaDetik: sisaDetik,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: AppStyle.softCard(
        color: AppStyle.card.withOpacity(0.88),
        borderColor: statusColor.withOpacity(0.18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: kategoriColor.withOpacity(0.14),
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
                  const SizedBox(height: 2),
                  Text(
                    '${formatRupiah(computer['hargaPerJam'])} / jam',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppStyle.muted,
                      fontSize: 13,
                    ),
                  ),
                  if (isUsed) ...[
                    const SizedBox(height: 5),
                    Text(
                      'Sisa $sisaWaktu',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: sisaWaktu == '00:00:00'
                            ? AppStyle.red
                            : AppStyle.orange,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 42,
              child: isAvailable
                  ? ElevatedButton(
                      onPressed: () {
                        showBookingDialog(computer);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppStyle.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Booking'),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: statusColor.withOpacity(0.25),
                        ),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildKategoriPc({
    required String kategori,
    required List<Map<String, dynamic>> data,
  }) {
    final color = getKategoriColor(kategori);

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
              getKategoriIcon(kategori),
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

  Widget bookingAppBarButton() {
    final newBookingCount = bookings.length - seenBookingCount;
    final showBadge = newBookingCount > 0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Booking Saya',
          onPressed: showBookingSayaSheet,
          icon: const Icon(Icons.event_note_rounded),
        ),
        if (showBadge)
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
    final tersediaCount =
        computers.where((pc) => pc['status'] == 'Tersedia').length;
    final dipakaiCount =
        computers.where((pc) => pc['status'] == 'Dipakai').length;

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
        title: const Text('Dashboard Member'),
        actions: [
          bookingAppBarButton(),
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
                onRefresh: loadData,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    profileCard(),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        statBox(
                          title: 'Tersedia',
                          value: '$tersediaCount PC',
                          color: AppStyle.green,
                          icon: Icons.check_circle_rounded,
                        ),
                        const SizedBox(width: 12),
                        statBox(
                          title: 'Dipakai',
                          value: '$dipakaiCount PC',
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