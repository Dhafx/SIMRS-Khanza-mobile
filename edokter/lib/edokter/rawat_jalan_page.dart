import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../config/api_config.dart';
import 'PemeriksaanRalanPage.dart';
import 'Resume_Rajal.dart';
import 'BillingPasienPage.dart';

class RawatJalanPage extends StatefulWidget {
  final String kdDokter;

  const RawatJalanPage({super.key, required this.kdDokter});

  @override
  State<RawatJalanPage> createState() => _RawatJalanPageState();
}

class _RawatJalanPageState extends State<RawatJalanPage> {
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
    setState(() => isLoading = true);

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
      "${ApiConfig.baseUrl}/reg_periksa",
    ).replace(queryParameters: queryParams);

    debugPrint("URL Panggilan: $uri");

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
      debugPrint("Error fetch pasien: $e");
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
        title: const Text("Rawat Jalan"),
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

            /// TOTAL PASIEN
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

            /// GRID AREA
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

                            if (constraints.maxWidth >= 1100) {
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

  /// ================= FILTER =================
  Widget _buildFilterSection() {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            bool isMobile = constraints.maxWidth < 600;

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                /// TANGGAL
                SizedBox(
                  width:
                      isMobile
                          ? constraints.maxWidth
                          : (constraints.maxWidth / 3) - 16,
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
                        fetchPasien();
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

                /// BULAN
                SizedBox(
                  width:
                      isMobile
                          ? constraints.maxWidth
                          : (constraints.maxWidth / 3) - 16,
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
                      fetchPasien(); // wajib
                    },
                  ),
                ),

                /// TAHUN
                SizedBox(
                  width:
                      isMobile
                          ? constraints.maxWidth
                          : (constraints.maxWidth / 3) - 16,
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
                      fetchPasien(); // wajib
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// ================= GRID CARD =================
  Widget _gridCard(Map<String, dynamic> pasien) {
    final theme = Theme.of(context);
    //final screenWidth = MediaQuery.of(context).size.width;

    final nama = pasien['nm_pasien']?.toString() ?? "-";
    final poli = pasien['nm_poli']?.toString() ?? "-";
    final status = pasien['status_bayar']?.toString() ?? "belum bayar";
    final noRawat = pasien['no_rawat']?.toString() ?? "-";
    final namaDokter = pasien['nm_dokter']?.toString() ?? "-";

    final penjamin = pasien['png_jawab']?.toString() ?? "-";
    final jk = pasien['jk']?.toString() ?? "-";
    final umur = pasien['umurdaftar']?.toString() ?? "-";
    final sttsUmur = pasien['sttsumur']?.toString() ?? "";

    String infoTambahan =
        (jk != "-" && umur != "-") ? " ($jk, $umur $sttsUmur)" : "";

    final isLunas = status.toLowerCase() == "sudah bayar";

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            // ignore: deprecated_member_use
            color: Colors.white.withOpacity(0.25),
            // ignore: deprecated_member_use
            border: Border.all(color: Colors.white.withOpacity(0.35)),
            boxShadow: [
              BoxShadow(
                // ignore: deprecated_member_use
                color: Colors.black.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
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
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isLunas
                              // ignore: deprecated_member_use
                              ? Colors.orange.withOpacity(0.25)
                              // ignore: deprecated_member_use
                              : Colors.grey.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                "$nama$infoTambahan",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                  color:
                      isLunas
                          ? const Color(0xFF0D47A1)
                          : const Color(0xFFB71C1C),
                  letterSpacing: 0.3,
                ),
              ),

              const SizedBox(height: 4),
              Text(
                poli,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 2),
              Text(
                namaDokter,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall!.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                penjamin,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall!.copyWith(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF00695C),
                ),
              ),

              const SizedBox(height: 8),

              /// BUTTON AREA (RESPONSIVE)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _actionButton(
                    icon: Icons.attach_money_outlined,
                    label: "Cost",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BillingPasienPage(noRawat: noRawat),
                        ),
                      );
                    },
                  ),

                  _actionButton(
                    icon: Icons.medical_services_outlined,
                    label: "Periksa",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => PemeriksaanRalanPage(
                                noRawat: noRawat,
                                loggedDoctorNIK: widget.kdDokter,
                              ),
                        ),
                      );
                    },
                  ),

                  _actionButton(
                    icon: Icons.description_outlined,
                    label: "Resume",
                    onTap: () {
                      Navigator.push(
                        context,
                        _createRoute(
                          ResumeRajalPage(
                            noRawat: noRawat,
                            kdDokter: widget.kdDokter,
                          ),
                        ),
                      );
                    },
                  ),

                  _actionButton(
                    icon: Icons.local_hospital_outlined,
                    label: "Operasi",
                    onTap: () async {
                      // kode operasi yang sekarang
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16, color: const Color(0xFF355C9A)),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFF4F5F8),
        foregroundColor: const Color(0xFF355C9A),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade300),
        ),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }
}
