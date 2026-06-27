import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_style.dart';

class BookingRequestPage extends StatefulWidget {
  const BookingRequestPage({super.key});

  @override
  State<BookingRequestPage> createState() => _BookingRequestPageState();
}

class _BookingRequestPageState extends State<BookingRequestPage> {
  List<Map<String, dynamic>> bookings = [];
  bool isLoading = true;
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    loadBookings();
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

  Future<void> loadBookings() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    final data = await ApiService.getAllBookings();

    if (!mounted) return;

    setState(() {
      bookings = data;
      isLoading = false;
    });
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

  Color statusColor(String status) {
    return AppStyle.statusColor(status);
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

  Future<bool> confirmDialog({
    required String title,
    required String message,
    required String confirmText,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppStyle.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: AppStyle.text,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Text(
            message,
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
              child: Text(confirmText),
            ),
          ],
        );
      },
    );

    return result == true;
  }

  Future<void> confirmApprove(Map<String, dynamic> booking) async {
    final confirm = await confirmDialog(
      title: 'Setujui Booking',
      message:
          'Setujui booking ${booking['nomorKomputer']} dari ${booking['namaMember']} dan mulai billing?',
      confirmText: 'Setujui',
    );

    if (!confirm) return;

    setState(() {
      isProcessing = true;
    });

    final result = await ApiService.startBilling(
      bookingId: getIntValue(booking['id']),
      userId: getIntValue(booking['userId']),
      computerId: getIntValue(booking['computerId']),
      nomorKomputer: booking['nomorKomputer'].toString(),
      kategori: booking['kategori'].toString(),
      namaMember: booking['namaMember'].toString(),
      durasiJam: getIntValue(booking['durasiJam']),
    );

    if (!mounted) return;

    setState(() {
      isProcessing = false;
    });

    if (result['success'] == true) {
      showMessage('Booking disetujui dan billing dimulai.');
    } else {
      showMessage(
        result['message']?.toString() ?? 'Gagal menyetujui booking.',
      );
    }

    await loadBookings();
  }

  Future<void> confirmReject(Map<String, dynamic> booking) async {
    final confirm = await confirmDialog(
      title: 'Tolak Booking',
      message: 'Yakin ingin menolak booking ${booking['nomorKomputer']}?',
      confirmText: 'Tolak',
    );

    if (!confirm) return;

    setState(() {
      isProcessing = true;
    });

    final message = await ApiService.updateBookingStatus(
      id: getIntValue(booking['id']),
      status: 'Ditolak',
    );

    if (!mounted) return;

    setState(() {
      isProcessing = false;
    });

    showMessage(message);
    await loadBookings();
  }

  Future<void> deleteOneBooking(Map<String, dynamic> booking) async {
    if (isProcessing) return;

    final id = getIntValue(booking['id']);

    if (id <= 0) {
      showMessage('ID booking tidak valid.');
      return;
    }

    final confirm = await confirmDialog(
      title: 'Hapus Booking?',
      message:
          'Yakin ingin menghapus booking ${booking['nomorKomputer']} dari ${booking['namaMember']}?',
      confirmText: 'Hapus',
    );

    if (!confirm) return;

    setState(() {
      isProcessing = true;
    });

    final message = await ApiService.deleteBooking(id: id);

    if (!mounted) return;

    setState(() {
      isProcessing = false;
    });

    showMessage(message);
    await loadBookings();
  }

  Future<void> deleteAllBookings() async {
    if (isProcessing || bookings.isEmpty) return;

    final confirm = await confirmDialog(
      title: 'Hapus Semua Booking?',
      message:
          'Semua data booking yang tidak sedang memiliki sesi aktif akan dihapus.',
      confirmText: 'Hapus Semua',
    );

    if (!confirm) return;

    setState(() {
      isProcessing = true;
    });

    final message = await ApiService.clearBookings();

    if (!mounted) return;

    setState(() {
      isProcessing = false;
    });

    showMessage(message);
    await loadBookings();
  }

  Widget infoText(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppStyle.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget bookingCard(Map<String, dynamic> booking) {
    final status = booking['status']?.toString() ?? '-';
    final isPending = status == 'Menunggu';
    final color = statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: AppStyle.softCard(
        color: AppStyle.card.withOpacity(0.92),
        borderColor: color.withOpacity(0.22),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.14),
                child: Icon(
                  Icons.event_note_rounded,
                  color: color,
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
                    fontSize: 17,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Hapus',
                onPressed: isProcessing
                    ? null
                    : () {
                        deleteOneBooking(booking);
                      },
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppStyle.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          infoText('Member', booking['namaMember'].toString()),
          infoText('Durasi', '${booking['durasiJam']} jam'),
          infoText('Total', formatRupiah(booking['totalHarga'])),
          infoText('Tanggal', booking['tanggal'].toString()),
          if (isPending) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        isProcessing ? null : () => confirmReject(booking),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppStyle.red,
                      side: BorderSide(
                        color: AppStyle.red.withOpacity(0.6),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        isProcessing ? null : () => confirmApprove(booking),
                    child: const Text('Setujui'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget headerCard() {
    final waitingCount =
        bookings.where((item) => item['status'] == 'Menunggu').length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppStyle.cardDecoration(
        borderColor: AppStyle.orange.withOpacity(0.22),
        glowColor: AppStyle.orange,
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
              Icons.event_available_rounded,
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
                  'Permintaan',
                  style: TextStyle(color: AppStyle.muted),
                ),
                const Text(
                  'Booking Member',
                  style: TextStyle(
                    color: AppStyle.text,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$waitingCount menunggu konfirmasi',
                  style: const TextStyle(color: AppStyle.orange),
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
        'Belum ada permintaan booking.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppStyle.muted,
          fontSize: 16,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.bg,
      appBar: AppBar(
        title: const Text('Permintaan Booking'),
        actions: [
          IconButton(
            tooltip: 'Hapus Semua',
            onPressed:
                bookings.isEmpty || isProcessing ? null : deleteAllBookings,
            icon: const Icon(Icons.delete_sweep_rounded),
          ),
        ],
      ),
      body: Container(
        decoration: AppStyle.pageGradient(),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: loadBookings,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    headerCard(),
                    const SizedBox(height: 18),
                    if (bookings.isEmpty)
                      emptyCard()
                    else
                      ...bookings.map(bookingCard),
                  ],
                ),
              ),
      ),
    );
  }
}