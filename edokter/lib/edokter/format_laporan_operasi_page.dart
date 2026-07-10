import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../config/api_config.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'laporan_operasi_page.dart';

class LaporanOperasiViewPage extends StatefulWidget {
  final String noRawat;
  final String kdDokter;
  final String nmDokter;

  const LaporanOperasiViewPage({
    super.key,
    required this.noRawat,
    required this.kdDokter,
    required this.nmDokter,
  });

  @override
  State<LaporanOperasiViewPage> createState() => _LaporanOperasiViewPageState();
}

class _LaporanOperasiViewPageState extends State<LaporanOperasiViewPage> {
  Map<String, dynamic>? laporanData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchLaporan();
  }

  Future<void> fetchLaporan() async {
    setState(() => isLoading = true);
    final uri = Uri.parse(
      "${ApiConfig.baseUrl}/getlaporanoperasipasien",
    ).replace(queryParameters: {"no_rawat": widget.noRawat});
    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final jsonResp = jsonDecode(response.body);
        final data = jsonResp['response'];
        laporanData =
            (data != null && data.isNotEmpty)
                ? Map<String, dynamic>.from(data[0])
                : null;
      } else {
        laporanData = null;
      }
    } catch (e) {
      debugPrint("Error fetch laporan operasi: $e");
      laporanData = null;
    }
    setState(() => isLoading = false);
  }

  String formatValue(dynamic val) =>
      (val == null || val.toString().isEmpty) ? "-" : val.toString();

  String formatDate(String? dt) {
    if (dt == null || dt.isEmpty) return "-";
    try {
      final parsed = DateTime.parse(dt);
      return "${parsed.day.toString().padLeft(2, '0')}-${parsed.month.toString().padLeft(2, '0')}-${parsed.year}";
    } catch (_) {
      return dt;
    }
  }

  String formatTime(String? dt) {
    if (dt == null || dt.isEmpty) return "-";
    try {
      final parsed = DateTime.parse(dt);
      return "${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}";
    } catch (_) {
      return dt;
    }
  }

  Widget _buildCell(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
      child: Text(
        "$label $value",
        style: const TextStyle(fontSize: 16, height: 1.6),
      ),
    );
  }

  Widget _buildTableRow(List<Widget> children) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children.map((c) => Expanded(child: c)).toList(),
    );
  }

  /// Fungsi untuk generate PDF
  Future<void> generatePdf() async {
    if (laporanData == null) return;

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build:
            (context) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                // Header Rumah Sakit
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(child: pw.Container()), // space left
                    pw.Expanded(
                      flex: 3,
                      child: pw.Column(
                        children: [
                          pw.Text(
                            "KLINIK UTAMA IBNU SINA",
                            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                            textAlign: pw.TextAlign.center,
                          ),
                          pw.Text(
                            "Lenek, Lombok Timur",
                            textAlign: pw.TextAlign.center,
                          ),
                          pw.Text(
                            "HP. 081939622111. e-mail : ibnusina1@gmail.com",
                            textAlign: pw.TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 12),

                // Form Title
                pw.Center(
                  child: pw.Text(
                    "FORMULIR LAPORAN OPERASI",
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.SizedBox(height: 8),

                // Identitas Pasien & Dokter
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Nama : ${formatValue(laporanData?['nm_pasien'])}",
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Umur : ${formatValue(laporanData?['umurdaftar'])} ${formatValue(laporanData?['sttsumur'])}",
                          ),
                        ),
                      ],
                    ),
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Ruangan : ${formatValue(laporanData?['nm_poli'])}",
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "No. RM : ${formatValue(laporanData?['no_rawat'])}",
                          ),
                        ),
                      ],
                    ),
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Ahli Bedah : ${formatValue(laporanData?['nm_dokter'])}\nAhli Anestesi : ${formatValue(laporanData?['ahli_anestesi'])}",
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Asisten : ${formatValue(laporanData?['asisten'])}\nPerawat/Instrumen : ${formatValue(laporanData?['perawat'])}",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 8),
                // Diagnosa
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Diagnosa Pra Bedah : ${formatValue(laporanData?['diagnosa_preop'])}",
                          ),
                        ),
                      ],
                    ),
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Diagnosa Pasca Bedah : ${formatValue(laporanData?['diagnosa_postop'])}",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 8),
                // Jenis & Macam Pembedahan
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Jenis Pembedahan : ${formatValue(laporanData?['nama_paket'])}",
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Macam Pembedahan :\n* ${formatValue(laporanData?['kategori'])}",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 8),
                // Jaringan & PA
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Jaringan yang dieksisi/ insisi : ${formatValue(laporanData?['jaringan_dieksekusi'])}",
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Dikirim untuk pemeriksaan PA :\n* YA  * TIDAK",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 8),
                // Jenis Anestesi
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Jenis Anestesi : ${formatValue(laporanData?['jenis_anasthesi'])}",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 8),
                // Waktu Operasi
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Tgl. Operasi : ${formatDate(laporanData?['tgl_operasi'])}",
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Jam Operasi Dimulai : ${formatTime(laporanData?['tgl_operasi'])}",
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Jam Operasi Selesai : ${formatTime(laporanData?['selesaioperasi'])}",
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Lama Operasi Berlangsung : ${formatValue(laporanData?['lama_operasi'])}",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 8),
                // Laporan Operasi
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(
                            "Laporan Operasi : ${formatValue(laporanData?['laporan_operasi'])}\n(Jika Perlu Dapat Dilanjutkan Di Halaman Sebaliknya)",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 24),
                // Footer Dokter
                pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text("Lenek ,"),
                      pw.Text("Dokter Ahli Bedah"),
                      pw.SizedBox(height: 8),
                      pw.BarcodeWidget(
                        data:
                            "${laporanData?['nm_dokter']} | No. Rawat: ${laporanData?['no_rawat']}",
                        barcode: pw.Barcode.qrCode(),
                        width: 100,
                        height: 100,
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text("${laporanData?['nm_dokter']}"),
                    ],
                  ),
                ),
              ],
            ),
      ),
    );

    //   await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Laporan Operasi"),
        centerTitle: true,
        backgroundColor: Colors.blueGrey.shade800,
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : laporanData == null
              ? const Center(child: Text("Belum ada data"))
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Tombol PDF
                    // Tombol PDF + Edit
                    // Tombol PDF + Edit
                    Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton.icon(
                            onPressed: generatePdf,
                            icon: const Icon(Icons.picture_as_pdf),
                            label: const Text("Buat PDF"),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () {
                              // Navigasi ke halaman edit
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => LaporanOperasiPage(
                                        noRawat: widget.noRawat,
                                        kdDokter: widget.kdDokter,
                                        nmDokter: widget.nmDokter,
                                      ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.edit),
                            label: const Text("Edit Laporan"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Tampilan halaman seperti Word
                    Center(
                      child: Container(
                        width: 1200,
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey.shade400),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade300,
                              blurRadius: 8,
                              offset: const Offset(4, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Header Rumah Sakit
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: const [
                                Text(
                                  "KLINIK UTAMA IBNU SINA",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text("Lenek, Lombok Timur"),
                                Text(
                                  "HP. 081939622111. e-mail : ibnusina1@gmail.com",
                                ),
                                SizedBox(height: 12),
                                Text(
                                  "FORMULIR LAPORAN OPERASI",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                SizedBox(height: 16),
                              ],
                            ),

                            // Identitas Pasien & Dokter
                            _buildTableRow([
                              _buildCell(
                                "Nama :",
                                formatValue(laporanData?['nm_pasien']),
                              ),
                              _buildCell(
                                "Umur :",
                                "${formatValue(laporanData?['umurdaftar'])} ${formatValue(laporanData?['sttsumur'])}",
                              ),
                            ]),
                            _buildTableRow([
                              _buildCell(
                                "Ruangan :",
                                formatValue(laporanData?['nm_poli']),
                              ),
                              _buildCell(
                                "No. RM :",
                                formatValue(laporanData?['no_rawat']),
                              ),
                            ]),
                            _buildTableRow([
                              _buildCell(
                                "Ahli Bedah :",
                                formatValue(laporanData?['nm_dokter']),
                              ),
                              _buildCell(
                                "Asisten :",
                                formatValue(laporanData?['asisten']),
                              ),
                            ]),

                            const SizedBox(height: 8),

                            // Diagnosa
                            _buildCell(
                              "Diagnosa Pra Bedah :",
                              formatValue(laporanData?['diagnosa_preop']),
                            ),
                            _buildCell(
                              "Diagnosa Pasca Bedah :",
                              formatValue(laporanData?['diagnosa_postop']),
                            ),

                            const SizedBox(height: 8),

                            // Jenis & Macam Pembedahan
                            _buildTableRow([
                              _buildCell(
                                "Jenis Pembedahan :",
                                formatValue(laporanData?['nama_paket']),
                              ),
                              _buildCell(
                                "Macam Pembedahan :\n* ${formatValue(laporanData?['kategori'])}",
                                "",
                              ),
                            ]),
                            const SizedBox(height: 8),

                            // Jenis & Macam Pembedahan
                            _buildTableRow([
                              _buildCell(
                                "Nomor implan :\n* ${formatValue(laporanData?['nomor_implan'])}",
                                "",
                              ),
                            ]),

                            const SizedBox(height: 8),

                            // Jaringan & PA
                            _buildTableRow([
                              _buildCell(
                                "Jaringan yang dieksisi/insisi :",
                                formatValue(
                                  laporanData?['jaringan_dieksekusi'],
                                ),
                              ),
                              _buildCell(
                                "Dikirim untuk pemeriksaan PA :",
                                formatValue(laporanData?['permintaan_pa']),
                              ),
                            ]),

                            const SizedBox(height: 8),

                            _buildCell(
                              "Jenis Anestesi :",
                              formatValue(laporanData?['jenis_anasthesi']),
                            ),
                            const SizedBox(height: 8),

                            // Waktu Operasi
                            _buildTableRow([
                              _buildCell(
                                "Tgl. Operasi :",
                                formatDate(laporanData?['tgl_operasi']),
                              ),
                              _buildCell(
                                "Jam Operasi Dimulai :",
                                formatTime(laporanData?['tgl_operasi']),
                              ),
                              _buildCell(
                                "Jam Operasi Selesai :",
                                formatTime(laporanData?['selesaioperasi']),
                              ),
                              _buildCell(
                                "Lama Operasi :",
                                formatValue(laporanData?['lama_operasi']),
                              ),
                            ]),

                            const SizedBox(height: 8),

                            _buildCell(
                              "Laporan Operasi :",
                              formatValue(laporanData?['laporan_operasi']),
                            ),

                            const SizedBox(height: 32),

                            // Footer Dokter
                            // Footer Dokter
                            Align(
                              alignment: Alignment.centerRight,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text("Lenek,"),
                                  const Text("Dokter Ahli Bedah"),
                                  const Text("Tanda Tangan"),
                                  const SizedBox(height: 8),

                                  // QR Code
                                  QrImageView(
                                    data:
                                        "${widget.nmDokter} | No. Rawat: ${widget.noRawat}",
                                    version: QrVersions.auto,
                                    size: 100,
                                  ),

                                  const SizedBox(height: 8),
                                  Text(widget.nmDokter),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }
}
