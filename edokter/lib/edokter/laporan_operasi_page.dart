import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'package:intl/intl.dart';

class LaporanOperasiPage extends StatefulWidget {
  final String noRawat;
  final String kdDokter; // ✅ TAMBAH INI
  final String nmDokter;
  final String? jenisPel;
  const LaporanOperasiPage({
    super.key,
    required this.noRawat,
    required this.kdDokter,
    required this.nmDokter,
    this.jenisPel,
  });

  @override
  State<LaporanOperasiPage> createState() => _LaporanOperasiPageState();
}

class _LaporanOperasiPageState extends State<LaporanOperasiPage> {
  @override
  void initState() {
    super.initState();

    // ✅ Auto isi operator dari dokter login
    operator1Controller.text = widget.kdDokter;
    namaDokterController.text = widget.nmDokter; // ✅ isi nama dokter

    final now = DateTime.now();

    tanggalController = TextEditingController(text: dateTimeFormat.format(now));

    tglOperasiController = TextEditingController(
      text: dateTimeFormat.format(now),
    );

    selesaiOperasiController = TextEditingController();
    status =
        widget.jenisPel != null && ["Ralan", "Ranap"].contains(widget.jenisPel)
            ? widget.jenisPel!
            : "";
    _getLaporanOperasi();
  }

  final _formKey = GlobalKey<FormState>();
  final DateFormat dateTimeFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

  late TextEditingController tanggalController;
  late TextEditingController selesaiOperasiController;
  late TextEditingController tglOperasiController;

  // Controllers

  final TextEditingController diagnosaPreController = TextEditingController();
  final TextEditingController diagnosaPostController = TextEditingController();
  final TextEditingController jaringanController = TextEditingController();

  String permintaanPa = "Tidak";
  final TextEditingController nomorImplanController = TextEditingController();
  final TextEditingController laporanOperasiController =
      TextEditingController();
  final TextEditingController kodePaketController = TextEditingController();
  final TextEditingController jenisAnastesiController = TextEditingController();
  String kategori = "-";
  final TextEditingController operator1Controller = TextEditingController();
  String status = "";
  final TextEditingController namaDokterController = TextEditingController();

  bool isLoading = false;

  final TextEditingController namaPaketController = TextEditingController();
  final TextEditingController hargaOperator1Controller =
      TextEditingController();

  @override
  void dispose() {
    tanggalController.dispose();
    diagnosaPreController.dispose();
    diagnosaPostController.dispose();
    jaringanController.dispose();
    selesaiOperasiController.dispose();
    nomorImplanController.dispose();
    laporanOperasiController.dispose();
    tglOperasiController.dispose();
    kodePaketController.dispose();
    jenisAnastesiController.dispose();
    operator1Controller.dispose();
    namaDokterController.dispose();
    namaPaketController.dispose();
    hargaOperator1Controller.dispose();
    super.dispose();
  }

  Future<void> _getLaporanOperasi() async {
    try {
      final url = Uri.parse(
        '${ApiConfig.baseUrl}/getlaporanoperasipasien',
      ).replace(queryParameters: {'no_rawat': widget.noRawat});

      final response = await http.get(url);

      if (response.statusCode != 200) {
        debugPrint("HTTP Error: ${response.statusCode}");
        return;
      }

      final data = jsonDecode(response.body);

      if (data == null || data['metaData'] == null) return;
      if (data['metaData']['code'] != 200) return;

      final responseData = data['response'];

      if (responseData == null ||
          responseData is! List ||
          responseData.isEmpty) {
        return;
      }

      final item = responseData.first;

      setState(() {
        // =========================
        // LAPORAN OPERASI
        // =========================
        tanggalController.text = item['tanggal']?.toString() ?? '';
        diagnosaPreController.text = item['diagnosa_preop']?.toString() ?? '';
        diagnosaPostController.text = item['diagnosa_postop']?.toString() ?? '';
        jaringanController.text = item['jaringan_dieksekusi']?.toString() ?? '';
        selesaiOperasiController.text =
            item['selesaioperasi']?.toString() ?? '';
        permintaanPa = item['permintaan_pa'] ?? "Tidak";
        nomorImplanController.text = item['nomor_implan']?.toString() ?? '';
        laporanOperasiController.text =
            item['laporan_operasi']?.toString() ?? '';

        // =========================
        // OPERASI
        // =========================
        tglOperasiController.text = item['tgl_operasi']?.toString() ?? '';
        jenisAnastesiController.text =
            item['jenis_anasthesi']?.toString() ?? '';

        // Aman untuk dropdown kategori
        final kategoriValue = item['kategori']?.toString() ?? "-";
        kategori =
            [
                  "-",
                  "Khusus",
                  "Besar",
                  "Sedang",
                  "Kecil",
                  "Elektive",
                  "Emergency",
                ].contains(kategoriValue)
                ? kategoriValue
                : "-";

        operator1Controller.text = item['operator1']?.toString() ?? '';

        // =========================
        // PAKET OPERASI (BARU)
        // =========================
        kodePaketController.text = item['kode_paket']?.toString() ?? '';
        namaPaketController.text = item['nama_paket']?.toString() ?? '';
        hargaOperator1Controller.text =
            item['biaya_operator1']?.toString() ?? '0';

        // =========================
        // DOKTER
        // =========================
        namaDokterController.text = item['nm_dokter']?.toString() ?? '';

        // =========================
        // STATUS (Dropdown Aman)
        // =========================
        final statusValue =
            item['status_lanjut']?.toString() ?? widget.jenisPel ?? "";
        status =
            ["", "Ralan", "Ranap"].contains(statusValue) ? statusValue : "";
      });
    } catch (e) {
      debugPrint("Error get laporan operasi: $e");
    }
  }

  Future<void> _selectDateTime(TextEditingController controller) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate == null) return;

    final pickedTime = await showTimePicker(
      // ignore: use_build_context_synchronously
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime == null) return;

    final finalDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    controller.text = dateTimeFormat.format(finalDateTime);
  }

  Future<void> _showPaketDialog() async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/getpaketoperasi');
      final response = await http.get(url);

      final data = jsonDecode(response.body);

      if (data['metaData']['code'] != 200) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal mengambil data paket")),
        );
        return;
      }

      List paketList = data['response'];

      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Pilih Paket Operasi"),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: ListView.builder(
                itemCount: paketList.length,
                itemBuilder: (context, index) {
                  final paket = paketList[index];

                  return ListTile(
                    title: Text(paket['nm_perawatan'] ?? ''),
                    subtitle: Text(
                      "Kode: ${paket['kode_paket']} | Harga: ${paket['operator1']}",
                    ),
                    onTap: () {
                      setState(() {
                        kodePaketController.text = paket['kode_paket'] ?? '';
                        namaPaketController.text = paket['nm_perawatan'] ?? '';
                        hargaOperator1Controller.text =
                            paket['operator1']?.toString() ?? '0';
                      });

                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          );
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(
        // ignore: use_build_context_synchronously
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> _simpanLaporan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    final url = Uri.parse('${ApiConfig.baseUrl}/saveLaporanOperasi');
    final body = {
      "no_rawat": widget.noRawat,
      "tanggal": tanggalController.text,
      "diagnosa_preop": diagnosaPreController.text,
      "diagnosa_postop": diagnosaPostController.text,
      "jaringan_dieksekusi": jaringanController.text,
      "selesai_operasi": selesaiOperasiController.text,
      "permintaan_pa": permintaanPa,
      "nomor_implan": nomorImplanController.text,
      "laporan_operasi": laporanOperasiController.text,
      "tgl_operasi": tglOperasiController.text,
      "kode_paket": kodePaketController.text,
      "jenis_anasthesi": jenisAnastesiController.text,
      "kategori": kategori,
      "operator1": operator1Controller.text,
      "biayaoperator1": hargaOperator1Controller.text, // ✅ TAMBAH
      "status": status,
    };

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      final data = jsonDecode(response.body);
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['metaData']['message'] ?? "Sukses")),
      );
      // ignore: use_build_context_synchronously
      if (response.statusCode == 200) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        // ignore: use_build_context_synchronously
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan data: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    bool readOnly = false,
    VoidCallback? onTap,
    IconData? icon,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      validator:
          (value) =>
              (value == null || value.isEmpty) ? "$label wajib diisi" : null,
      decoration: InputDecoration(
        isDense: true, // 🔥 penting
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12, // dari 18 → 12
          horizontal: 16,
        ),
        labelText: label,
        prefixIcon: icon != null ? Icon(icon, size: 20) : null,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: value,
      isDense: true,
      items:
          items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 16,
        ),
        labelText: label,
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _sectionCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),

          // 🔥 JARAK ANTAR FIELD
          ...children.map(
            (child) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: child,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTwoColumnRow(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children:
            children
                .map(
                  (child) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: child,
                    ),
                  ),
                )
                .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6FA),
      appBar: AppBar(title: const Text("Laporan Operasi"), centerTitle: true),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Info Card
                  Card(
                    color: Colors.white,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.description,
                            color: Color(0xff2F80ED),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "No Rawat: ${widget.noRawat}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),

                  // SECTION PAKET OPERASI (DIPINDAH KE ATAS)
                  _sectionCard("Paket Operasi", [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        int crossAxisCount =
                            constraints.maxWidth > 900
                                ? 3
                                : constraints.maxWidth > 600
                                ? 2
                                : 1;

                        return GridView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio:
                                    6, // 👈 ini bikin pendek & modern
                              ),
                          children: [
                            TextFormField(
                              controller: kodePaketController,
                              readOnly: true,
                              validator:
                                  (value) =>
                                      (value == null || value.isEmpty)
                                          ? "Kode Paket wajib diisi"
                                          : null,
                              decoration: InputDecoration(
                                isDense: true, // 👈 penting
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 16,
                                ),
                                labelText: "Kode Paket",
                                prefixIcon: const Icon(Icons.local_hospital),
                                suffixIcon: const Icon(Icons.search),
                                filled: true,
                                fillColor:
                                    Theme.of(
                                      context,
                                    ).colorScheme.surfaceContainerHighest,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onTap: _showPaketDialog,
                            ),
                            _buildTextField(
                              "Nama Paket",
                              namaPaketController,
                              readOnly: true,
                            ),
                            _buildTextField(
                              "Harga Operator 1",
                              hargaOperator1Controller,
                              readOnly: true,
                            ),
                          ],
                        );
                      },
                    ),
                  ]),

                  // Pre Operasi
                  _sectionCard("Pre Operasi", [
                    _buildTwoColumnRow([
                      _buildTextField(
                        "Tanggal Operasi",
                        tanggalController,
                        readOnly: true,
                        onTap: () => _selectDateTime(tanggalController),
                        icon: Icons.calendar_today,
                      ),
                      _buildTextField(
                        "Jenis Anastesi",
                        jenisAnastesiController,
                      ),
                    ]),
                    _buildTextField(
                      "Diagnosa Pre Operasi",
                      diagnosaPreController,
                      maxLines: 3,
                    ),
                  ]),

                  // Operasi
                  _sectionCard("Operasi", [
                    _buildTextField(
                      "Tindakan / Diagnosa Post Operasi",
                      diagnosaPostController,
                      maxLines: 3,
                    ),
                    _buildTwoColumnRow([
                      _buildTextField(
                        "Jaringan Dieksekusi",
                        jaringanController,
                      ),
                      _buildTextField(
                        "Selesai Operasi",
                        selesaiOperasiController,
                        readOnly: true,
                        onTap: () => _selectDateTime(selesaiOperasiController),
                        icon: Icons.calendar_today,
                      ),
                    ]),
                    _buildTwoColumnRow([
                      _buildDropdown(
                        "Permintaan PA",
                        permintaanPa,
                        ["Ya", "Tidak"],
                        (val) => setState(() => permintaanPa = val ?? "Tidak"),
                      ),
                      _buildTextField("Nomor Implan", nomorImplanController),
                    ]),
                  ]),

                  // Post Operasi
                  _sectionCard("Post Operasi", [
                    _buildTextField(
                      "Laporan Operasi",
                      laporanOperasiController,
                      maxLines: 3,
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        int crossAxisCount =
                            constraints.maxWidth > 900
                                ? 4
                                : constraints.maxWidth > 600
                                ? 2
                                : 1;

                        return GridView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 6,
                              ),
                          children: [
                            _buildDropdown(
                              "Kategori",
                              kategori,
                              [
                                "-",
                                "Khusus",
                                "Besar",
                                "Sedang",
                                "Kecil",
                                "Elektive",
                                "Emergency",
                              ],
                              (val) => setState(() => kategori = val ?? "-"),
                            ),
                            _buildTextField(
                              "Operator (KD)",
                              operator1Controller,
                              readOnly: true,
                            ),
                            _buildTextField(
                              "Nama Dokter",
                              namaDokterController,
                              readOnly: true,
                            ),
                            _buildDropdown(
                              "Status",
                              status,
                              ["", "Ralan", "Ranap"],
                              (val) => setState(() => status = val ?? ""),
                            ),
                          ],
                        );
                      },
                    ),
                  ]),

                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: FilledButton(
                      onPressed: isLoading ? null : _simpanLaporan,
                      child:
                          isLoading
                              ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                              : const Text(
                                "Simpan Laporan",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Loading overlay
          if (isLoading)
            Container(
              color: Colors.black45,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
