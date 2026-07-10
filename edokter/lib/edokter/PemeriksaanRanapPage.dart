import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class PemeriksaanRanapPage extends StatefulWidget {
  final String noRawat;
  final String loggedDoctorNIK;

  const PemeriksaanRanapPage({
    super.key,
    required this.noRawat,
    required this.loggedDoctorNIK,
  });

  @override
  State<PemeriksaanRanapPage> createState() => _PemeriksaanRanapPageState();
}

class _PemeriksaanRanapPageState extends State<PemeriksaanRanapPage> {
  List<Map<String, dynamic>> pemeriksaanList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPemeriksaan();
  }

  Future<void> fetchPemeriksaan() async {
    setState(() => isLoading = true);
    final uri = Uri.parse(
      "${ApiConfig.baseUrl}/getpemeriksaaninap",
    ).replace(queryParameters: {"no_rawat": widget.noRawat});

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final jsonResp = jsonDecode(response.body);
        if (jsonResp['metaData']?['code'] == 200) {
          final List data = jsonResp['response'] ?? [];
          pemeriksaanList = data.cast<Map<String, dynamic>>();
        } else {
          pemeriksaanList = [];
        }
      } else {
        pemeriksaanList = [];
      }
    } catch (e) {
      debugPrint("Error fetch pemeriksaan ranap: $e");
      pemeriksaanList = [];
    }

    setState(() => isLoading = false);
  }

  Widget _infoTag(String label, {bool isActive = true}) {
    final bgColor = isActive ? Colors.green.shade50 : Colors.grey.shade200;
    final iconColor = Colors.green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isActive)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Icon(Icons.check, size: 16, color: iconColor),
            ),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pemeriksaanCard(Map<String, dynamic> data, ThemeData theme) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${data['tgl_perawatan'] ?? '-'} (${data['source'] == 'ralan' ? 'Rawat Jalan' : 'Rawat Inap'})",
                  style: theme.textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  data['jam_rawat'] ?? "-",
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildTag("Suhu", data['suhu_tubuh']),
                _buildTag("Tensi", data['tensi']),
                _buildTag("Nadi", data['nadi']),
                _buildTag("Respirasi", data['respirasi']),
                _buildTag("SpO2", data['spo2']),
                _buildTag("BB", data['berat']),
                _buildTag("TB", data['tinggi']),
                _buildTag("GCS", data['gcs']),
                _buildTag("Kesadaran", data['kesadaran']),
                _buildTag("Lingkar Perut", data['lingkar_perut']),
                _buildTag("Keluhan", data['keluhan']),
                _buildTag("Pemeriksaan", data['pemeriksaan']),
                _buildTag("Penilaian", data['penilaian']),
                _buildTag("RTL", data['rtl']),
                _buildTag("Instruksi", data['instruksi']),
                _buildTag("Evaluasi", data['evaluasi']),
                _buildTag("Alergi", data['alergi']),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String label, dynamic value) {
    if (value == null || value.toString().isEmpty || value == "-") {
      return const SizedBox();
    }
    return _infoTag("$label: ${value.toString()}");
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pemeriksaan Rawat Inap & Jalan"),
        centerTitle: true,
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : pemeriksaanList.isEmpty
              ? const Center(child: Text("Belum ada data pemeriksaan"))
              : RefreshIndicator(
                onRefresh: fetchPemeriksaan,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: pemeriksaanList.length,
                  itemBuilder:
                      (context, index) =>
                          _pemeriksaanCard(pemeriksaanList[index], theme),
                ),
              ),
    );
  }
}
