import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_style.dart';

class BillingHistoryPage extends StatefulWidget {
  const BillingHistoryPage({super.key});

  @override
  State<BillingHistoryPage> createState() => _BillingHistoryPageState();
}

class _BillingHistoryPageState extends State<BillingHistoryPage> {
  List<Map<String, dynamic>> history = [];
  bool isLoading = true;
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  int getIntNumber(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  double getNumber(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  double get totalSemuaTransaksi {
    double total = 0;

    for (final item in history) {
      total += getNumber(item['totalHarga']);
    }

    return total;
  }

  DateTime? parseDateTime(dynamic value) {
    if (value == null) return null;

    final text = value.toString();

    if (text.isEmpty || text == 'null' || text == '0000-00-00 00:00:00') {
      return null;
    }

    try {
      return DateTime.parse(text.replaceFirst(' ', 'T'));
    } catch (_) {
      return null;
    }
  }

  Future<void> loadHistory() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    final data = await ApiService.getBillingHistory();

    final sortedData = List<Map<String, dynamic>>.from(data);

    sortedData.sort((a, b) {
      final endA = parseDateTime(a['endTime']);
      final endB = parseDateTime(b['endTime']);

      if (endA != null && endB != null) {
        return endB.compareTo(endA);
      }

      return getIntNumber(b['id']).compareTo(getIntNumber(a['id']));
    });

    if (!mounted) return;

    setState(() {
      history = sortedData;
      isLoading = false;
    });
  }

  String formatRupiah(dynamic value) {
    final number = getNumber(value).round();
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

  String formatDurasi(int menit) {
    if (menit <= 0) return '0 menit';

    final jam = menit ~/ 60;
    final sisaMenit = menit % 60;

    if (jam > 0 && sisaMenit > 0) {
      return '$jam jam $sisaMenit menit';
    }

    if (jam > 0) {
      return '$jam jam';
    }

    return '$sisaMenit menit';
  }

  String twoDigit(int value) {
    return value.toString().padLeft(2, '0');
  }

  String formatTanggal(dynamic value) {
    final dateTime = parseDateTime(value);

    if (dateTime == null) {
      return '-';
    }

    final tanggal = twoDigit(dateTime.day);
    final bulan = twoDigit(dateTime.month);
    final tahun = dateTime.year;
    final jam = twoDigit(dateTime.hour);
    final menit = twoDigit(dateTime.minute);
    final detik = twoDigit(dateTime.second);

    return '$tanggal-$bulan-$tahun $jam:$menit:$detik';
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

  Future<void> deleteOneHistory(Map<String, dynamic> item) async {
    if (isProcessing) return;

    final id = getIntNumber(item['id']);

    if (id <= 0) {
      showMessage('ID riwayat tidak valid.');
      return;
    }

    final confirm = await confirmDialog(
      title: 'Hapus Riwayat?',
      message:
          'Yakin ingin menghapus riwayat ${item['nomorKomputer']} - ${item['namaPelanggan']}?',
      confirmText: 'Hapus',
    );

    if (!confirm) return;

    setState(() {
      isProcessing = true;
    });

    final message = await ApiService.deleteBillingHistory(id: id);

    if (!mounted) return;

    setState(() {
      isProcessing = false;
    });

    showMessage(message);
    await loadHistory();
  }

  Future<void> deleteAllHistory() async {
    if (isProcessing || history.isEmpty) return;

    final confirm = await confirmDialog(
      title: 'Hapus Semua Riwayat?',
      message:
          'Semua riwayat billing yang sudah selesai akan dihapus. Data yang masih aktif tidak ikut dihapus.',
      confirmText: 'Hapus Semua',
    );

    if (!confirm) return;

    setState(() {
      isProcessing = true;
    });

    final message = await ApiService.clearBillingHistory();

    if (!mounted) return;

    setState(() {
      isProcessing = false;
    });

    showMessage(message);
    await loadHistory();
  }

  Widget infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              title,
              style: const TextStyle(
                color: AppStyle.muted,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: const TextStyle(
                color: AppStyle.text,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget historyCard(Map<String, dynamic> item) {
    final namaPelanggan = item['namaPelanggan']?.toString() ?? '-';
    final nomorKomputer = item['nomorKomputer']?.toString() ?? '-';
    final kategori = item['kategori']?.toString() ?? '-';
    final durasiMenit = getIntNumber(item['durasiMenit']);
    final durasiPaketMenit = getIntNumber(item['durasiPaketMenit']);
    final totalHarga = getNumber(item['totalHarga']);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: AppStyle.softCard(
        color: AppStyle.card.withOpacity(0.92),
        borderColor: AppStyle.green.withOpacity(0.20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: AppStyle.green.withOpacity(0.14),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: AppStyle.green,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$nomorKomputer - $namaPelanggan',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppStyle.text,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Hapus',
                      onPressed: isProcessing
                          ? null
                          : () {
                              deleteOneHistory(item);
                            },
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppStyle.red,
                      ),
                    ),
                  ],
                ),
                Text(
                  kategori,
                  style: TextStyle(
                    color: AppStyle.kategoriColor(kategori),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                infoRow('Mulai', formatTanggal(item['startTime'])),
                infoRow('Selesai', formatTanggal(item['endTime'])),
                infoRow('Durasi', formatDurasi(durasiMenit)),
                if (durasiPaketMenit > 0)
                  infoRow('Paket', formatDurasi(durasiPaketMenit)),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: AppStyle.green.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppStyle.green.withOpacity(0.20),
                    ),
                  ),
                  child: Text(
                    'Total: ${formatRupiah(totalHarga)}',
                    style: const TextStyle(
                      color: AppStyle.green,
                      fontWeight: FontWeight.w900,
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

  Widget headerCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppStyle.cardDecoration(
        borderColor: AppStyle.green.withOpacity(0.22),
        glowColor: AppStyle.green,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: AppStyle.mainGradient,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.history_rounded,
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
                      'Detail Transaksi',
                      style: TextStyle(color: AppStyle.muted),
                    ),
                    const Text(
                      'Riwayat Billing',
                      style: TextStyle(
                        color: AppStyle.text,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${history.length} transaksi selesai',
                      style: const TextStyle(color: AppStyle.green),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: AppStyle.softCard(
              color: AppStyle.green.withOpacity(0.12),
              borderColor: AppStyle.green.withOpacity(0.20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Semua Transaksi',
                  style: TextStyle(
                    color: AppStyle.muted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(totalSemuaTransaksi),
                  style: const TextStyle(
                    color: AppStyle.green,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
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
        'Belum ada riwayat billing.',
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
        title: const Text('Riwayat Billing'),
        actions: [
          IconButton(
            tooltip: 'Hapus Semua',
            onPressed: history.isEmpty || isProcessing ? null : deleteAllHistory,
            icon: const Icon(Icons.delete_sweep_rounded),
          ),
        ],
      ),
      body: Container(
        decoration: AppStyle.pageGradient(),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: loadHistory,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    headerCard(),
                    const SizedBox(height: 18),
                    if (history.isEmpty)
                      emptyCard()
                    else
                      ...history.map(historyCard),
                  ],
                ),
              ),
      ),
    );
  }
}