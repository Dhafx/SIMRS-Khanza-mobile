import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

extension ColorUtils on Color {
  /// Darken the color by [amount] (0.0 - 1.0)
  Color darken([double amount = .1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  /// Lighten the color by [amount] (0.0 - 1.0)
  Color lighten([double amount = .1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslLight = hsl.withLightness(
      (hsl.lightness + amount).clamp(0.0, 1.0),
    );
    return hslLight.toColor();
  }
}

class PemeriksaanRalanPage extends StatefulWidget {
  final String noRawat;
  final String loggedDoctorNIK;

  const PemeriksaanRalanPage({
    super.key,
    required this.noRawat,
    required this.loggedDoctorNIK,
  });

  @override
  State<PemeriksaanRalanPage> createState() => _PemeriksaanRalanPageState();
}

class _PemeriksaanRalanPageState extends State<PemeriksaanRalanPage> {
  List<Map<String, dynamic>> pemeriksaanList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPemeriksaan();
  }

  Future<void> fetchPemeriksaan() async {
    setState(() => isLoading = true);
    try {
      final uri = Uri.parse(
        "${ApiConfig.baseUrl}/getpemeriksaanralan",
      ).replace(queryParameters: {"no_rawat": widget.noRawat});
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
      debugPrint("Error fetch pemeriksaan: $e");
      pemeriksaanList = [];
    }
    setState(() => isLoading = false);
  }

  Widget _buildDraggableTextField(
    TextEditingController controller, {
    int maxLines = 1,
    String? label,
  }) {
    return DragTarget<String>(
      onAcceptWithDetails: (DragTargetDetails<String> details) {
        final draggedText = details.data;

        final currentText = controller.text.trim();

        if (currentText.isEmpty) {
          controller.text = draggedText;
        } else {
          controller.text = "$currentText\n$draggedText";
        }

        controller.selection = TextSelection.fromPosition(
          TextPosition(offset: controller.text.length),
        );
      },

      builder: (context, candidateData, rejectedData) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              maxLines: maxLines,
              decoration: InputDecoration(
                labelText: label,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // =================== Build Pemeriksaan Item ===================
  Widget _buildPemeriksaanItem(Map<String, dynamic> item) {
    bool hasValue(dynamic v) =>
        v != null && v.toString().trim().isNotEmpty && v != '-';
    final type = item['type']?.toString() ?? '';

    if (type == 'lab') {
      final header = (item['header'] as Map?)?.cast<String, dynamic>() ?? {};
      final detail = (item['detail'] as List?) ?? [];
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
                final data = (d as Map).cast<String, dynamic>();
                List<String> parts = [];
                if (hasValue(data['Pemeriksaan'])) {
                  parts.add(data['Pemeriksaan']);
                }
                String nilai = data['nilai']?.toString() ?? '';
                if (hasValue(data['satuan'])) nilai += " ${data['satuan']}";
                if (nilai.isNotEmpty) parts.add(nilai);
                if (hasValue(data['nilai_rujukan'])) {
                  parts.add("(${data['nilai_rujukan']})");
                }
                return ListTile(
                  title: buildDraggableText(
                    parts.join(" - "),
                    color: Colors.orange,
                  ),
                );
              }).toList(),
        ),
      );
    }

    if (type == 'resep') {
      final header = (item['header'] as Map?)?.cast<String, dynamic>() ?? {};
      final detail = (item['detail'] as List?) ?? [];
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
                final data = (d as Map).cast<String, dynamic>();
                String text = '';
                if (hasValue(data['nama_brng'])) text += data['nama_brng'];
                if (hasValue(data['jml'])) {
                  text +=
                      text.isEmpty
                          ? data['jml'].toString()
                          : " - ${data['jml']}";
                }
                if (hasValue(data['aturan_pakai'])) {
                  text +=
                      text.isEmpty
                          ? data['aturan_pakai']
                          : " - ${data['aturan_pakai']}";
                }
                return ListTile(
                  title: buildDraggableText(text, color: Colors.green),
                );
              }).toList(),
        ),
      );
    }

    return const SizedBox.shrink();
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

  static const kesadaranOptions = [
    'Compos Mentis',
    'Somnolence',
    'Sopor',
    'Coma',
    'Alert',
    'Confusion',
    'Voice',
    'Pain',
    'Unresponsive',
    'Apatis',
    'Delirium',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pemeriksaan Rawat Jalan"),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: FilledButton.icon(
              icon: const Icon(Icons.add),
              label: const Text("Tambah"),
              onPressed: () => _openInputDialog(),
            ),
          ),
        ],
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
                  itemBuilder: (context, index) {
                    final data = pemeriksaanList[index];
                    return _pemeriksaanCard(data, theme);
                  },
                ),
              ),
    );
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
            // Header + jam + edit
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  data['tgl_perawatan'] ?? "-",
                  style: theme.textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      data['jam_rawat'] ?? "-",
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blueAccent),
                      tooltip: "Update Pemeriksaan",
                      onPressed: () => _openUpdateDialog(data),
                    ),
                  ],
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

  void _openInputDialog({Map<String, dynamic>? data}) async {
    final controllers = <String, TextEditingController>{};
    const fields = [
      'suhu_tubuh',
      'tensi',
      'nadi',
      'respirasi',
      'spo2',
      'berat',
      'tinggi',
      'gcs',
      'kesadaran',
      'lingkar_perut',
      'keluhan',
      'pemeriksaan',
      'penilaian',
      'rtl',
      'instruksi',
      'evaluasi',
      'alergi',
    ];

    for (var field in fields) {
      controllers[field] = TextEditingController(
        text: data?[field]?.toString() ?? '',
      );
    }

    // Ambil data API untuk kolom kanan
    List<Map<String, dynamic>> apiData = [];
    try {
      final uri = Uri.parse(
        "${ApiConfig.baseUrl}/cekralan",
      ).replace(queryParameters: {"no_rawat": widget.noRawat});
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final jsonResp = jsonDecode(response.body);
        apiData = List<Map<String, dynamic>>.from(jsonResp['response'] ?? []);
      }
    } catch (e) {
      debugPrint("Error fetch API data: $e");
    }

    const bigFields = [
      'pemeriksaan',
      'penilaian',
      'rtl',
      'instruksi',
      'evaluasi',
    ];
    final smallFields =
        controllers.entries.where((e) => !bigFields.contains(e.key)).toList();
    final verticalFields =
        controllers.entries.where((e) => bigFields.contains(e.key)).toList();

    showDialog(
      // ignore: use_build_context_synchronously
      context: context,
      barrierDismissible: false,
      builder: (context) {
        bool isLoading = false;

        return StatefulBuilder(
          builder: (context, setState) {
            Future<void> submitData() async {
              setState(() => isLoading = true);
              final now = DateTime.now();
              final payload = {
                'no_rawat': widget.noRawat,
                'tgl_perawatan':
                    data?['tgl_perawatan'] ??
                    "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
                'jam_rawat':
                    data?['jam_rawat'] ??
                    "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
                'nip': widget.loggedDoctorNIK,
              };
              controllers.forEach((k, c) => payload[k] = c.text);

              try {
                final response = await http.post(
                  Uri.parse("${ApiConfig.baseUrl}/simpantPemeriksaanRalan"),
                  headers: {"Content-Type": "application/json"},
                  body: jsonEncode(payload),
                );
                final jsonResp = jsonDecode(response.body);
                if (response.statusCode == 200 &&
                    jsonResp['metaData']?['code'] == 200) {
                  // ignore: use_build_context_synchronously
                  Navigator.pop(context);
                  fetchPemeriksaan();
                  showSoftMaterial3Message(
                    // ignore: use_build_context_synchronously
                    context,
                    data == null
                        ? "Data berhasil ditambahkan"
                        : "Data berhasil diperbarui",
                    success: true,
                  );
                } else {
                  showSoftMaterial3Message(
                    // ignore: use_build_context_synchronously
                    context,
                    "Gagal: ${jsonResp['metaData']?['message'] ?? 'Error'}",
                    success: false,
                  );
                }
              } catch (e) {
                showSoftMaterial3Message(
                  // ignore: use_build_context_synchronously
                  context,
                  "Terjadi kesalahan: $e",
                  success: false,
                );
              } finally {
                setState(() => isLoading = false);
              }
            }

            return AlertDialog(
              title: Text(
                data == null ? "Tambah Pemeriksaan" : "Update Pemeriksaan",
              ),
              content: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                  maxWidth: MediaQuery.of(context).size.width * 0.95,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---------- KIRI (Input) ----------
                    Flexible(
                      flex: 2, // kiri lebih lebar
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.8,
                        ),
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Small fields 2 per row
                                Column(
                                  children: List.generate(
                                    (smallFields.length / 2).ceil(),
                                    (rowIndex) {
                                      final firstIndex = rowIndex * 2;
                                      final secondIndex = firstIndex + 1;
                                      final firstField =
                                          smallFields[firstIndex];
                                      final secondField =
                                          secondIndex < smallFields.length
                                              ? smallFields[secondIndex]
                                              : null;

                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: _buildSmallField(
                                                firstField,
                                                setState,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            if (secondField != null)
                                              Expanded(
                                                child: _buildSmallField(
                                                  secondField,
                                                  setState,
                                                ),
                                              )
                                            else
                                              const Spacer(),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // Big fields
                                // Big fields (vertical)
                                ...verticalFields.map(
                                  (e) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: _buildDraggableTextField(
                                      e.value,
                                      maxLines: 6,
                                      label: _formatLabel(e.key),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // ---------- KANAN (API Data) ----------
                    Flexible(
                      flex: 1, // kanan lebih sempit
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.8,
                        ),
                        child:
                            apiData.isEmpty
                                ? const Center(
                                  child: Text("Belum ada data API"),
                                )
                                : SingleChildScrollView(
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children:
                                          apiData
                                              .map(
                                                (item) =>
                                                    _buildPemeriksaanItem(item),
                                              )
                                              .toList(),
                                    ),
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Batal"),
                ),
                FilledButton(
                  onPressed: isLoading ? null : submitData,
                  child:
                      isLoading
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : Text(data == null ? "Simpan" : "Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSmallField(
    MapEntry<String, TextEditingController> fieldEntry,
    void Function(void Function()) setState,
  ) {
    if (fieldEntry.key == 'kesadaran') {
      return DropdownButtonFormField<String>(
        value: fieldEntry.value.text.isEmpty ? null : fieldEntry.value.text,
        decoration: InputDecoration(
          labelText: fieldEntry.key.replaceAll('_', ' '),
          filled: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        items:
            kesadaranOptions
                .map((opt) => DropdownMenuItem(value: opt, child: Text(opt)))
                .toList(),
        onChanged: (val) {
          setState(() => fieldEntry.value.text = val ?? '');
        },
      );
    } else {
      return _buildDraggableTextField(
        fieldEntry.value,
        maxLines: 1,
        label: fieldEntry.key.replaceAll('_', ' '),
      );
    }
  }

  void _openUpdateDialog(Map<String, dynamic> data) =>
      _openInputDialog(data: data);

  String _formatLabel(String key) => key
      .replaceAll('_', ' ')
      .splitMapJoin(
        RegExp(r'(^\w)|(\s\w)'),
        onMatch: (m) => m[0]!.toUpperCase(),
        onNonMatch: (n) => n,
      );

  // ---- Material 3 Soft Message ----
  // --- Extension untuk darken / lighten ---

  // --- Material 3 soft message ---
  void showSoftMaterial3Message(
    BuildContext context,
    String message, {
    bool success = true,
    Duration duration = const Duration(seconds: 3),
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Warna soft Material 3
    final bgColor =
        success
            ? colorScheme.secondaryContainer.lighten(0.05)
            : colorScheme.errorContainer.lighten(0.05);
    final borderColor =
        success
            ? colorScheme.secondary.darken(0.1)
            : colorScheme.error.darken(0.1);
    final textColor =
        success
            ? colorScheme.onSecondaryContainer
            : colorScheme.onErrorContainer;
    final icon = success ? Icons.check_circle : Icons.error;

    late OverlayEntry overlay;

    overlay = OverlayEntry(
      builder:
          (context) => Positioned(
            top: 50,
            left: 16,
            right: 16,
            child: Material(
              color: Colors.transparent,
              child: TweenAnimationBuilder<Offset>(
                tween: Tween(begin: const Offset(0, -1), end: Offset.zero),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutBack,
                builder: (context, offset, child) {
                  return FractionalTranslation(
                    translation: offset,
                    child: child,
                  );
                },
                child: AnimatedOpacity(
                  opacity: 1,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(icon, color: textColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            message,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => overlay.remove(),
                          child: Icon(Icons.close, color: textColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
    );

    Overlay.of(context).insert(overlay);

    Future.delayed(duration, () {
      overlay.remove();
    });
  }
}
