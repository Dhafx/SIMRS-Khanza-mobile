import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ResumeRajalPage extends StatefulWidget {
  final String noRawat;
  final String kdDokter;

  const ResumeRajalPage({
    super.key,
    required this.noRawat,
    required this.kdDokter,
  });

  @override
  State<ResumeRajalPage> createState() => _ResumeRajalPageState();
}

class _ResumeRajalPageState extends State<ResumeRajalPage> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  late Future<List<dynamic>> _futurePemeriksaan;

  // Controller untuk semua field
  final TextEditingController keluhanController = TextEditingController();
  final TextEditingController jalannyaPenyakitController =
      TextEditingController();
  final TextEditingController pemeriksaanController = TextEditingController();
  final TextEditingController laboratController = TextEditingController();
  final TextEditingController diagnosaUtamaController = TextEditingController();
  final TextEditingController kdDiagnosaUtamaController =
      TextEditingController();
  final TextEditingController diagnosaSekunderController =
      TextEditingController();
  final TextEditingController kdDiagnosaSekunderController =
      TextEditingController();
  final TextEditingController prosedurUtamaController = TextEditingController();
  final TextEditingController kdProsedurUtamaController =
      TextEditingController();
  final TextEditingController kondisiPulangController = TextEditingController();
  final TextEditingController obatPulangController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchResume();
    _futurePemeriksaan = fetchPemeriksaanRalanWithLab();
  }

  Future<void> fetchResume() async {
    setState(() => isLoading = true);
    try {
      final uri = Uri.parse(
        "${ApiConfig.baseUrl}/getResumePasien",
      ).replace(queryParameters: {"no_rawat": widget.noRawat});
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final jsonResp = jsonDecode(response.body);
        final data = jsonResp['response'];
        if (data != null) {
          // Set semua field resume jika sudah pernah disimpan
          keluhanController.text = data['keluhan_utama'] ?? '';
          jalannyaPenyakitController.text = data['jalannya_penyakit'] ?? '';
          pemeriksaanController.text = data['pemeriksaan_penunjang'] ?? '';
          laboratController.text = data['hasil_laborat'] ?? '';
          diagnosaUtamaController.text = data['diagnosa_utama'] ?? '';
          kdDiagnosaUtamaController.text = data['kd_diagnosa_utama'] ?? '';
          diagnosaSekunderController.text = data['diagnosa_sekunder'] ?? '';
          kdDiagnosaSekunderController.text =
              data['kd_diagnosa_sekunder'] ?? '';
          prosedurUtamaController.text = data['prosedur_utama'] ?? '';
          kdProsedurUtamaController.text = data['kd_prosedur_utama'] ?? '';
          kondisiPulangController.text = data['kondisi_pulang'] ?? '';
          obatPulangController.text = data['obat_pulang'] ?? '';
        }
      } else {
        debugPrint("Resume pasien tidak ditemukan atau error");
      }
    } catch (e) {
      debugPrint("Error fetch resume: $e");
    }
    setState(() => isLoading = false);
  }

  Widget buildDraggableText(String text, {Color color = Colors.blue}) {
    return Draggable<String>(
      data: text,
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(text, style: const TextStyle(color: Colors.white)),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.3, child: Text(text)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(text),
      ),
    );
  }

  Future<void> saveResume() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    final body = {
      'no_rawat': widget.noRawat,
      'kd_dokter': widget.kdDokter,
      'keluhan_utama': keluhanController.text,
      'jalannya_penyakit': jalannyaPenyakitController.text,
      'pemeriksaan_penunjang': pemeriksaanController.text,
      'hasil_laborat': laboratController.text,
      'diagnosa_utama': diagnosaUtamaController.text,
      'kd_diagnosa_utama': kdDiagnosaUtamaController.text,
      'diagnosa_sekunder': diagnosaSekunderController.text,
      'kd_diagnosa_sekunder': kdDiagnosaSekunderController.text,
      'prosedur_utama': prosedurUtamaController.text,
      'kd_prosedur_utama': kdProsedurUtamaController.text,
      'kondisi_pulang': kondisiPulangController.text,
      'obat_pulang': obatPulangController.text,
    };

    try {
      final uri = Uri.parse("${ApiConfig.baseUrl}/saveResumePasien");
      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      final resp = jsonDecode(response.body);
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(
          // ignore: use_build_context_synchronously
          context,
        ).showSnackBar(SnackBar(content: Text(resp['metaData']['message'])));
      } else {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp['metaData']['message'] ?? "Gagal menyimpan"),
          ),
        );
      }
    } catch (e) {
      debugPrint("Error save resume: $e");
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Terjadi kesalahan saat menyimpan")),
      );
    }

    setState(() => isLoading = false);
  }

  Future<List<dynamic>> fetchPemeriksaanRalanWithLab() async {
    try {
      final uri = Uri.parse(
        "${ApiConfig.baseUrl}/cekralan",
      ).replace(queryParameters: {"no_rawat": widget.noRawat});
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final jsonResp = jsonDecode(response.body);
        return jsonResp['response'] ?? [];
      }
    } catch (e) {
      debugPrint("Error fetch pemeriksaan: $e");
    }
    return [];
  }

  @override
  void dispose() {
    keluhanController.dispose();
    jalannyaPenyakitController.dispose();
    pemeriksaanController.dispose();
    laboratController.dispose();
    diagnosaUtamaController.dispose();
    kdDiagnosaUtamaController.dispose();
    diagnosaSekunderController.dispose();
    kdDiagnosaSekunderController.dispose();
    prosedurUtamaController.dispose();
    kdProsedurUtamaController.dispose();
    kondisiPulangController.dispose();
    obatPulangController.dispose();
    super.dispose();
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    bool requiredField = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DragTarget<String>(
        onAcceptWithDetails: (details) {
          final droppedText = details.data;

          final currentText = controller.text;
          controller.text =
              currentText.isEmpty ? droppedText : "$currentText\n$droppedText";

          controller.selection = TextSelection.fromPosition(
            TextPosition(offset: controller.text.length),
          );

          setState(() {});
        },
        builder: (context, candidateData, rejectedData) {
          return TextFormField(
            controller: controller,
            maxLines: maxLines,
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
              filled: candidateData.isNotEmpty,
              fillColor: candidateData.isNotEmpty ? Colors.green.shade50 : null,
            ),
            validator: (val) {
              if (requiredField && (val == null || val.isEmpty)) {
                return "$label wajib diisi";
              }
              return null;
            },
          );
        },
      ),
    );
  }

  Widget _buildPemeriksaanItem(Map<String, dynamic> item) {
    final type = item['type']?.toString() ?? '';

    bool hasValue(dynamic v) {
      if (v == null) return false;
      final s = v.toString().trim();
      return s.isNotEmpty && s != '-';
    }

    // ===================== RALAN =====================
    // ===================== RALAN =====================
    if (type == 'ralan') {
      final Map<String, dynamic> header =
          (item['header'] as Map?)?.cast<String, dynamic>() ?? {};

      return Card(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: ListTile(
          title: Text(
            "${header['tgl_perawatan'] ?? ''} ${header['jam_rawat'] ?? ''}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasValue(header['suhu_tubuh']) || hasValue(header['tensi']))
                buildDraggableText(
                  "Suhu: ${header['suhu_tubuh'] ?? '-'}, "
                  "Tensi: ${header['tensi'] ?? '-'}",
                ),

              if (hasValue(header['nadi']) || hasValue(header['respirasi']))
                buildDraggableText(
                  "Nadi: ${header['nadi'] ?? '-'}, "
                  "Resp: ${header['respirasi'] ?? '-'}",
                ),

              if (hasValue(header['berat']) || hasValue(header['tinggi']))
                buildDraggableText(
                  "Berat/Tinggi: ${header['berat'] ?? '-'} / "
                  "${header['tinggi'] ?? '-'}",
                ),

              if (hasValue(header['spo2']) || hasValue(header['gcs']))
                buildDraggableText(
                  "SpO2: ${header['spo2'] ?? '-'}, "
                  "GCS: ${header['gcs'] ?? '-'}",
                ),

              if (hasValue(header['kesadaran']))
                buildDraggableText("Kesadaran: ${header['kesadaran']}"),

              if (hasValue(header['keluhan']))
                buildDraggableText(
                  "Keluhan: ${header['keluhan']}",
                  color: Colors.deepPurple,
                ),

              if (hasValue(header['pemeriksaan']))
                buildDraggableText(
                  "Pemeriksaan: ${header['pemeriksaan']}",
                  color: Colors.indigo,
                ),
            ],
          ),
        ),
      );
    }

    // ===================== LAB =====================
    if (type == 'lab') {
      final Map<String, dynamic> header =
          (item['header'] as Map?)?.cast<String, dynamic>() ?? {};
      final List<dynamic> detail = (item['detail'] as List?) ?? [];

      return Card(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: ExpansionTile(
          title: Text(
            "${header['tgl_periksa'] ?? ''} ${header['jam'] ?? ''} [Lab]",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle:
              hasValue(header['nm_perawatan'])
                  ? Text("Jenis: ${header['nm_perawatan']}")
                  : null,
          children:
              detail.map((d) {
                final Map<String, dynamic> data =
                    (d as Map).cast<String, dynamic>();

                List<Widget> labItems = [];

                List<String> parts = [];

                String? namaPemeriksaan;

                if (hasValue(data['pemeriksaan'])) {
                  namaPemeriksaan = data['pemeriksaan'];
                } else if (hasValue(data['Pemeriksaan'])) {
                  namaPemeriksaan = data['Pemeriksaan'];
                }

                if (namaPemeriksaan != null) {
                  parts.add(namaPemeriksaan);
                }

                String nilaiBagian = "";

                if (hasValue(data['nilai'])) {
                  nilaiBagian += data['nilai'].toString();
                }

                if (hasValue(data['satuan'])) {
                  nilaiBagian +=
                      nilaiBagian.isEmpty
                          ? data['satuan']
                          : " ${data['satuan']}";
                }

                if (nilaiBagian.isNotEmpty) {
                  parts.add(nilaiBagian);
                }

                if (hasValue(data['nilai_rujukan'])) {
                  parts.add("(${data['nilai_rujukan']})");
                }

                if (parts.isNotEmpty) {
                  labItems.add(
                    buildDraggableText(parts.join(" - "), color: Colors.orange),
                  );
                }

                return ListTile(
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: labItems,
                  ),
                );
              }).toList(),
        ),
      );
    }

    // ===================== RESEP =====================
    if (type == 'resep') {
      final Map<String, dynamic> header =
          (item['header'] as Map?)?.cast<String, dynamic>() ?? {};
      final List<dynamic> detail = (item['detail'] as List?) ?? [];

      return Card(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: ExpansionTile(
          title: Text(
            "${header['tgl_perawatan'] ?? ''} ${header['jam'] ?? ''} [RESEP]",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          subtitle:
              hasValue(header['no_resep'])
                  ? Text("No Resep: ${header['no_resep']}")
                  : null,
          children:
              detail.map((d) {
                final Map<String, dynamic> data =
                    (d as Map).cast<String, dynamic>();

                List<Widget> resepItems = [];

                String? namaObat =
                    hasValue(data['nama_brng'])
                        ? data['nama_brng']
                        : hasValue(data['kode_brng'])
                        ? data['kode_brng']
                        : null;

                String textGabungan = "";

                if (namaObat != null) {
                  textGabungan += namaObat;
                }

                if (hasValue(data['jml'])) {
                  textGabungan +=
                      textGabungan.isEmpty
                          ? data['jml'].toString()
                          : " - ${data['jml']}";
                }

                if (hasValue(data['aturan_pakai'])) {
                  textGabungan +=
                      textGabungan.isEmpty
                          ? data['aturan_pakai']
                          : " - ${data['aturan_pakai']}";
                }

                if (textGabungan.isNotEmpty) {
                  resepItems.add(
                    buildDraggableText(textGabungan, color: Colors.green),
                  );
                }

                return ListTile(
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: resepItems,
                  ),
                );
              }).toList(),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Resume Pasien Rawat Jalan"),
        centerTitle: true,
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : Row(
                children: [
                  // Kolom kiri: Form resume
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _buildTextField(
                              "Keluhan Utama",
                              keluhanController,
                              maxLines: 2,
                            ),
                            _buildTextField(
                              "Jalannya Penyakit",
                              jalannyaPenyakitController,
                              maxLines: 3,
                            ),
                            _buildTextField(
                              "Pemeriksaan Penunjang",
                              pemeriksaanController,
                              maxLines: 3,
                            ),
                            _buildTextField(
                              "Hasil Laborat",
                              laboratController,
                              maxLines: 3,
                            ),
                            _buildTextField(
                              "Diagnosa Utama",
                              diagnosaUtamaController,
                            ),
                            _buildTextField(
                              "Kode Diagnosa Utama",
                              kdDiagnosaUtamaController,
                            ),
                            _buildTextField(
                              "Diagnosa Sekunder",
                              diagnosaSekunderController,
                            ),
                            _buildTextField(
                              "Kode Diagnosa Sekunder",
                              kdDiagnosaSekunderController,
                            ),
                            _buildTextField(
                              "Prosedur Utama",
                              prosedurUtamaController,
                            ),
                            _buildTextField(
                              "Kode Prosedur Utama",
                              kdProsedurUtamaController,
                            ),
                            _buildTextField(
                              "Kondisi Pulang",
                              kondisiPulangController,
                            ),
                            _buildTextField(
                              "Obat Pulang",
                              obatPulangController,
                              maxLines: 3,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: saveResume,
                              icon: const Icon(Icons.save),
                              label: const Text("Simpan / Update Resume"),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Kolom kanan: List pemeriksaan ralan + lab
                  Expanded(
                    flex: 1,
                    child: Container(
                      color: Colors.grey[100],
                      child: Column(
                        children: [
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(
                              "Hasil Pemeriksaan Rawat Jalan & Lab",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Expanded(
                            child: FutureBuilder<List<dynamic>>(
                              future: _futurePemeriksaan,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                } else if (snapshot.hasError) {
                                  return Center(
                                    child: Text(
                                      "Error: ${snapshot.error.toString()}",
                                    ),
                                  );
                                } else if (!snapshot.hasData ||
                                    snapshot.data!.isEmpty) {
                                  return const Center(
                                    child: Text("Tidak ada data pemeriksaan"),
                                  );
                                } else {
                                  final data = snapshot.data!;
                                  return ListView.builder(
                                    itemCount: data.length,
                                    itemBuilder: (context, index) {
                                      return _buildPemeriksaanItem(
                                        data[index] as Map<String, dynamic>,
                                      );
                                    },
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
    );
  }
}
