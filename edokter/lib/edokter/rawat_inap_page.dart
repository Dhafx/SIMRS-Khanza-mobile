import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'BillingPasienPage.dart';
import 'PemeriksaanRanapPage.dart';
import 'format_laporan_operasi_page.dart';
import 'laporan_operasi_page.dart';

class RawatInapPage extends StatefulWidget {
  final String kdDokter;

  const RawatInapPage({super.key, required this.kdDokter});

  @override
  State<RawatInapPage> createState() => _RawatInapPageState();
}

class _RawatInapPageState extends State<RawatInapPage> {
  List<Map<String, dynamic>> pasienList = [];
  bool isLoading = true;

  int? selectedBulan;
  int? selectedTahun;
  DateTime? selectedTanggal;

  final List<int> bulanList = List.generate(12, (index) => index + 1);
  final List<int> tahunList = List.generate(
    5,
    (index) => DateTime.now().year - 2 + index,
  );

  @override
  void initState() {
    super.initState();
    selectedBulan = DateTime.now().month;
    selectedTahun = DateTime.now().year;
    fetchPasien();
  }

  Future<void> fetchPasien() async {
    if (selectedTanggal == null &&
        (selectedBulan == null || selectedTahun == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Pilih tanggal atau bulan & tahun terlebih dahulu."),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
      pasienList = [];
    });

    Map<String, String> queryParams = {"kd_dokter": widget.kdDokter};

    if (selectedTanggal != null) {
      queryParams["tanggal"] =
          "${selectedTanggal!.year.toString().padLeft(4, '0')}-"
          "${selectedTanggal!.month.toString().padLeft(2, '0')}-"
          "${selectedTanggal!.day.toString().padLeft(2, '0')}";
    } else {
      queryParams["bulan"] = selectedBulan?.toString() ?? "";
      queryParams["tahun"] = selectedTahun?.toString() ?? "";
    }

    final uri = Uri.parse(
      "${ApiConfig.baseUrl}/reg_periksainap",
    ).replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        pasienList =
            data['success'] == true
                ? List<Map<String, dynamic>>.from(data['data'] ?? [])
                : [];
      } else {
        pasienList = [];
      }
    } catch (e) {
      pasienList = [];
      debugPrint("Error fetch pasien ranap: $e");
    }

    setState(() => isLoading = false);
  }

  Route _createRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final offsetAnimation = Tween(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(animation);
        return SlideTransition(
          position: offsetAnimation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFEAF3F9),
      appBar: AppBar(
        title: const Text("Rawat Inap"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEAF3F9), Color(0xFFD6E4F0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            _buildFilterSection(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Total Pasien: ${pasienList.length}",
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child:
                  isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : pasienList.isEmpty
                      ? const Center(child: Text("Tidak ada data pasien"))
                      : RefreshIndicator(
                        onRefresh: fetchPasien,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            int crossAxisCount;

                            if (constraints.maxWidth >= 1200) {
                              crossAxisCount = 3;
                            } else if (constraints.maxWidth >= 700) {
                              crossAxisCount = 2;
                            } else {
                              crossAxisCount = 1;
                            }

                            return MasonryGridView.count(
                              padding: const EdgeInsets.all(16),
                              crossAxisCount: crossAxisCount,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              itemCount: pasienList.length,
                              itemBuilder: (context, index) {
                                return _gridCard(pasienList[index]);
                              },
                            );
                          },
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: selectedTanggal ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (pickedDate != null) {
                        setState(() {
                          selectedTanggal = pickedDate;
                          selectedBulan = null;
                          selectedTahun = null;
                        });
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: "Tanggal",
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      child: Text(
                        selectedTanggal == null
                            ? "-"
                            : "${selectedTanggal!.day.toString().padLeft(2, '0')}-"
                                "${selectedTanggal!.month.toString().padLeft(2, '0')}-"
                                "${selectedTanggal!.year}",
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: selectedBulan,
                    decoration: const InputDecoration(
                      labelText: "Bulan",
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items:
                        bulanList
                            .map(
                              (b) =>
                                  DropdownMenuItem(value: b, child: Text("$b")),
                            )
                            .toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedBulan = val;
                        selectedTanggal = null;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: selectedTahun,
                    decoration: const InputDecoration(
                      labelText: "Tahun",
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items:
                        tahunList
                            .map(
                              (t) =>
                                  DropdownMenuItem(value: t, child: Text("$t")),
                            )
                            .toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedTahun = val;
                        selectedTanggal = null;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: fetchPasien,
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
              ),
              child: const Text("Terapkan Filter"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleOperasi(String noRawat, String nmDpjp) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final uri = Uri.parse(
        '${ApiConfig.baseUrl}/getlaporanoperasipasien',
      ).replace(queryParameters: {'no_rawat': noRawat});

      final response = await http.get(uri);
      // ignore: use_build_context_synchronously
      Navigator.pop(context);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['metaData']['code'] == 200 &&
            data['response'] != null &&
            (data['response'] as List).isNotEmpty) {
          Navigator.push(
            // ignore: use_build_context_synchronously
            context,
            _createRoute(
              LaporanOperasiViewPage(
                noRawat: noRawat,
                kdDokter: widget.kdDokter,
                nmDokter: nmDpjp,
              ),
            ),
          );
        } else {
          Navigator.push(
            // ignore: use_build_context_synchronously
            context,
            _createRoute(
              LaporanOperasiPage(
                noRawat: noRawat,
                kdDokter: widget.kdDokter,
                nmDokter: nmDpjp,
                jenisPel: "Ralan",
              ),
            ),
          );
        }
      }
    } catch (e) {
      // ignore: use_build_context_synchronously
      Navigator.pop(context);
      ScaffoldMessenger.of(
        // ignore: use_build_context_synchronously
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 12),
      ),
    );
  }

  Widget _gridCard(Map<String, dynamic> pasien) {
    final theme = Theme.of(context);

    final nama = pasien['nm_pasien']?.toString() ?? "-";
    final umurDaftar = pasien['umurdaftar']?.toString() ?? "-";
    final kel = pasien['jk']?.toString() ?? "-";
    final sttsUmur = pasien['sttsumur']?.toString() ?? "";
    final noRawat = pasien['no_rawat']?.toString() ?? "-";
    final statusPulang = pasien['stts_pulang']?.toString() ?? "-";
    final kdKamar = pasien['nm_bangsal']?.toString() ?? "-";
    final pngJawab = pasien['png_jawab']?.toString() ?? "-";
    final nmDpjp = pasien['nm_dpjp']?.toString() ?? "-";
    final tglMasuk = pasien['tgl_masuk'] ?? "-";
    final jamMasuk = pasien['jam_masuk'] ?? "-";
    final tglKeluar = pasien['tgl_keluar'] ?? "-";
    final jamKeluar = pasien['jam_keluar'] ?? "-";

    final isPulang = statusPulang.toLowerCase().contains("pulang");

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                noRawat,
                style: theme.textTheme.labelMedium!.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color:
                      isPulang
                          // ignore: deprecated_member_use
                          ? Colors.green.withOpacity(0.1)
                          // ignore: deprecated_member_use
                          : Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusPulang,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isPulang ? Colors.green : Colors.orange,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          /// NAMA PASIEN
          Text(
            nama,
            style: theme.textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            "$kel • $umurDaftar $sttsUmur",
            style: theme.textTheme.bodySmall!.copyWith(
              color: Colors.grey.shade600,
            ),
          ),

          const Divider(height: 20),

          _infoRow(Icons.bed_outlined, "Kamar", kdKamar),
          _infoRow(Icons.login, "Masuk", "$tglMasuk $jamMasuk"),
          _infoRow(Icons.logout, "Keluar", "$tglKeluar $jamKeluar"),
          _infoRow(Icons.shield_outlined, "Jaminan", pngJawab),
          _infoRow(Icons.person_outline, "DPJP", nmDpjp),

          const SizedBox(height: 14),

          /// ACTION BUTTONS
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _actionButton(
                icon: Icons.attach_money_outlined,
                label: "Cost",
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BillingPasienPage(noRawat: noRawat),
                      ),
                    ),
              ),
              _actionButton(
                icon: Icons.medical_services_outlined,
                label: "Periksa",
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => PemeriksaanRanapPage(
                              noRawat: noRawat,
                              loggedDoctorNIK: widget.kdDokter,
                            ),
                      ),
                    ),
              ),
              _actionButton(icon: Icons.description_outlined, label: "Resume"),
              _actionButton(
                icon: Icons.local_hospital_outlined,
                label: "Operasi",
                onTap: () => _handleOperasi(noRawat, nmDpjp),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.blueGrey),
          const SizedBox(width: 8),
          Text("$title: ", style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value, softWrap: true, maxLines: 3)),
        ],
      ),
    );
  }
}
