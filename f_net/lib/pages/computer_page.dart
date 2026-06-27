import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_style.dart';

class ComputerPage extends StatefulWidget {
  const ComputerPage({super.key});

  @override
  State<ComputerPage> createState() => _ComputerPageState();
}

class _ComputerPageState extends State<ComputerPage> {
  final TextEditingController nomorController = TextEditingController();
  final TextEditingController spesifikasiController = TextEditingController();
  final TextEditingController hargaController = TextEditingController();

  List<Map<String, dynamic>> computers = [];

  bool isLoading = true;
  bool isSaving = false;

  String selectedKategori = 'Reguler';
  String selectedStatus = 'Tersedia';

  final List<String> kategoriList = ['Reguler', 'VIP', 'SVIP'];
  final List<String> statusList = ['Tersedia', 'Dipakai', 'Maintenance'];

  @override
  void initState() {
    super.initState();
    loadComputers();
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

  Future<void> loadComputers() async {
    setState(() {
      isLoading = true;
    });

    final data = await ApiService.getComputers();

    if (!mounted) return;

    setState(() {
      computers = data;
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

  Color getKategoriColor(String kategori) {
    return AppStyle.kategoriColor(kategori);
  }

  Color getStatusColor(String status) {
    return AppStyle.statusColor(status);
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

  void clearForm() {
    nomorController.clear();
    spesifikasiController.clear();
    hargaController.clear();
    selectedKategori = 'Reguler';
    selectedStatus = 'Tersedia';
  }

  Future<void> showComputerDialog({
    Map<String, dynamic>? computer,
  }) async {
    final isEdit = computer != null;

    if (isEdit) {
      nomorController.text = computer['nomor']?.toString() ?? '';
      spesifikasiController.text = computer['spesifikasi']?.toString() ?? '';
      hargaController.text = getDoubleValue(computer['hargaPerJam'])
          .round()
          .toString();
      selectedKategori = computer['kategori']?.toString() ?? 'Reguler';
      selectedStatus = computer['status']?.toString() ?? 'Tersedia';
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
                isEdit ? 'Edit Data Komputer' : 'Tambah Komputer',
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
                      controller: nomorController,
                      enabled: !dialogSaving,
                      style: const TextStyle(color: AppStyle.text),
                      decoration: const InputDecoration(
                        labelText: 'Nomor Komputer',
                        hintText: 'Contoh: REG-01',
                        prefixIcon: Icon(Icons.desktop_windows_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: selectedKategori,
                      dropdownColor: AppStyle.card,
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                        prefixIcon: Icon(Icons.category_rounded),
                      ),
                      items: kategoriList.map((kategori) {
                        return DropdownMenuItem(
                          value: kategori,
                          child: Text(
                            kategori,
                            style: const TextStyle(color: AppStyle.text),
                          ),
                        );
                      }).toList(),
                      onChanged: dialogSaving
                          ? null
                          : (value) {
                              if (value != null) {
                                setDialogState(() {
                                  selectedKategori = value;
                                });
                              }
                            },
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: spesifikasiController,
                      enabled: !dialogSaving,
                      maxLines: 3,
                      style: const TextStyle(color: AppStyle.text),
                      decoration: const InputDecoration(
                        labelText: 'Spesifikasi',
                        hintText: 'Contoh: Ryzen 5, RTX, 16GB RAM',
                        prefixIcon: Icon(Icons.memory_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: hargaController,
                      enabled: !dialogSaving,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: AppStyle.text),
                      decoration: const InputDecoration(
                        labelText: 'Harga Per Jam',
                        hintText: 'Contoh: 4000',
                        prefixIcon: Icon(Icons.payments_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: selectedStatus,
                      dropdownColor: AppStyle.card,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        prefixIcon: Icon(Icons.info_rounded),
                      ),
                      items: statusList.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(
                            status,
                            style: const TextStyle(color: AppStyle.text),
                          ),
                        );
                      }).toList(),
                      onChanged: dialogSaving
                          ? null
                          : (value) {
                              if (value != null) {
                                setDialogState(() {
                                  selectedStatus = value;
                                });
                              }
                            },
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
                          final nomor = nomorController.text.trim();
                          final spesifikasi =
                              spesifikasiController.text.trim();
                          final harga = double.tryParse(
                            hargaController.text.trim(),
                          );

                          if (nomor.isEmpty ||
                              spesifikasi.isEmpty ||
                              harga == null ||
                              harga <= 0) {
                            showMessage('Data komputer wajib lengkap.');
                            return;
                          }

                          setDialogState(() {
                            dialogSaving = true;
                          });

                          String message;

                          if (isEdit) {
                            message = await ApiService.updateComputer(
                              id: getIntValue(computer['id']),
                              nomor: nomor,
                              kategori: selectedKategori,
                              spesifikasi: spesifikasi,
                              hargaPerJam: harga,
                              status: selectedStatus,
                            );
                          } else {
                            message = await ApiService.addComputer(
                              nomor: nomor,
                              kategori: selectedKategori,
                              spesifikasi: spesifikasi,
                              hargaPerJam: harga,
                              status: selectedStatus,
                            );
                          }

                          if (!mounted) return;

                          Navigator.pop(dialogContext);
                          showMessage(message);
                          await loadComputers();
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

  Future<void> deleteComputer(Map<String, dynamic> computer) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppStyle.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Hapus Komputer',
            style: TextStyle(
              color: AppStyle.text,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Text(
            'Yakin ingin menghapus ${computer['nomor']}?',
            style: const TextStyle(color: AppStyle.muted),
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
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      final message = await ApiService.deleteComputer(
        id: getIntValue(computer['id']),
      );

      showMessage(message);
      await loadComputers();
    }
  }

  Widget computerCard(Map<String, dynamic> computer) {
    final kategori = computer['kategori']?.toString() ?? 'Reguler';
    final status = computer['status']?.toString() ?? 'Tersedia';

    final kategoriColor = getKategoriColor(kategori);
    final statusColor = getStatusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppStyle.softCard(
        color: AppStyle.card.withOpacity(0.92),
        borderColor: statusColor.withOpacity(0.20),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: kategoriColor.withOpacity(0.14),
          child: Icon(
            getKategoriIcon(kategori),
            color: kategoriColor,
          ),
        ),
        title: Text(
          '${computer['nomor']} - $kategori',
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
                '${formatRupiah(computer['hargaPerJam'])} / jam',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppStyle.muted,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 6),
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
        trailing: PopupMenuButton<String>(
          color: AppStyle.card,
          iconColor: AppStyle.text,
          onSelected: (value) {
            if (value == 'edit') {
              showComputerDialog(computer: computer);
            } else if (value == 'delete') {
              deleteComputer(computer);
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
        borderColor: AppStyle.cyan.withOpacity(0.22),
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
              Icons.settings_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Setting',
                  style: TextStyle(color: AppStyle.muted),
                ),
                Text(
                  'Data Komputer',
                  style: TextStyle(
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
    );
  }

  @override
  void dispose() {
    nomorController.dispose();
    spesifikasiController.dispose();
    hargaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.bg,
      appBar: AppBar(
        title: const Text('Data Komputer'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppStyle.blue,
        foregroundColor: Colors.white,
        onPressed: () => showComputerDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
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
                    headerCard(),
                    const SizedBox(height: 18),
                    if (computers.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: AppStyle.cardDecoration(
                          glowColor: AppStyle.purple,
                        ),
                        child: const Text(
                          'Belum ada data komputer.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppStyle.muted),
                        ),
                      )
                    else
                      ...computers.map(computerCard),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
      ),
    );
  }
}