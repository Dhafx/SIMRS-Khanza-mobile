import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class BillingPasienPage extends StatefulWidget {
  final String noRawat;

  const BillingPasienPage({super.key, required this.noRawat});

  @override
  State<BillingPasienPage> createState() => _BillingPasienPageState();
}

class _BillingPasienPageState extends State<BillingPasienPage> {
  List<Map<String, dynamic>> billingList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBilling();
  }

  Future<void> fetchBilling() async {
    setState(() => isLoading = true);

    final uri = Uri.parse(
      "${ApiConfig.baseUrl}/getBillingPasien",
    ).replace(queryParameters: {"no_rawat": widget.noRawat});

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final jsonResp = jsonDecode(response.body);
        if (jsonResp['metaData']?['code'] == 200) {
          final List data = jsonResp['response'] ?? [];
          billingList = data.cast<Map<String, dynamic>>();

          billingList.sort(
            (a, b) => (a['noindex'] ?? 0).compareTo(b['noindex'] ?? 0),
          );
        } else {
          billingList = [];
        }
      } else {
        billingList = [];
      }
    } catch (e) {
      debugPrint("Error fetch billing: $e");
      billingList = [];
    }

    setState(() => isLoading = false);
  }

  double _calculateTotal(List<Map<String, dynamic>> items) {
    return items.fold(
      0,
      (sum, item) => sum + (item['totalbiaya']?.toDouble() ?? 0),
    );
  }

  String formatValue(dynamic val) {
    if (val == null) return '-';
    if (val is num && val == 0) return '';
    return val.toString();
  }

  @override
  Widget build(BuildContext context) {
    final grandTotal = _calculateTotal(billingList);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Invoice Pasien"),
        centerTitle: true,
        backgroundColor: Colors.blueGrey.shade800,
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : billingList.isEmpty
              ? const Center(child: Text("Belum ada data billing"))
              : RefreshIndicator(
                onRefresh: fetchBilling,
                child: SingleChildScrollView(
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 24),
                      padding: const EdgeInsets.all(32),
                      width:
                          MediaQuery.of(context).size.width *
                          0.8, // width ala dokumen Word
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.shade300,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // HEADER ala Word
                          Text(
                            "KLINIK UTAMA IBNU SINA",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Times New Roman',
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Invoice Pasien",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Times New Roman',
                              color: Colors.blueGrey.shade700,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Divider(
                            thickness: 2,
                            color: Colors.blueGrey.shade100,
                          ),
                          const SizedBox(height: 16),

                          // INFORMASI PASIEN
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _infoBox(
                                title: "Dari",
                                content:
                                    "KLINIK UTAMA IBNU SINA\nLENEK, LOMBOK TIMUR\nHP. 081939622111. e-mail : ibnusina1@gmail.com",
                              ),
                              const SizedBox(width: 12),
                              _infoBox(
                                title: "Kepada",
                                content:
                                    billingList.isNotEmpty
                                        ? billingList.first['nm_perawatan'] ??
                                            '-'
                                        : '-',
                              ),
                              const SizedBox(width: 12),
                              _infoBox(
                                title: "Order Info",
                                content:
                                    "Order ID: ${billingList.isNotEmpty ? billingList.first['no'] ?? '-' : '-'}\nAccount: ${billingList.isNotEmpty ? billingList.first['no_rawat'] ?? '-' : '-'}",
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // TABEL ala Word
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Column(
                              children: [
                                _tableHeader(),
                                const Divider(color: Colors.grey, height: 0),
                                ...billingList.map((e) => _tableRow(e)),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // GRAND TOTAL ala Word
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blueGrey.shade50,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.grey.shade400),
                            ),
                            child: _subtotalRow(
                              "Total",
                              grandTotal,
                              isBold: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
    );
  }

  // INFO BOX
  Widget _infoBox({required String title, required String content}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: 'Times New Roman',
            ),
          ),
          const SizedBox(height: 4),
          Text(content, style: TextStyle(fontFamily: 'Times New Roman')),
        ],
      ),
    );
  }

  // HEADER TABEL ala Word
  Widget _tableHeader() {
    return Container(
      color: Colors.blueGrey.shade100,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: const [
          Expanded(
            flex: 1,
            child: Text("No", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            flex: 4,
            child: Text(
              "Nama Item",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              "Jumlah",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text("Biaya", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            flex: 2,
            child: Text(
              "Total Biaya",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ROW ITEM ala Word
  Widget _tableRow(Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          Expanded(flex: 1, child: Text(formatValue(data['no']))),
          Expanded(flex: 4, child: Text(formatValue(data['nm_perawatan']))),
          Expanded(flex: 2, child: Text(formatValue(data['jumlah']))),
          Expanded(flex: 2, child: Text(formatValue(data['biaya']))),
          Expanded(flex: 2, child: Text(formatValue(data['totalbiaya']))),
        ],
      ),
    );
  }

  // TOTAL ROW
  Widget _subtotalRow(String label, double total, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          flex: 8,
          child: Text(
            label,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontFamily: 'Times New Roman',
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            "Rp. ${total.toStringAsFixed(0)}",
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontFamily: 'Times New Roman',
            ),
          ),
        ),
      ],
    );
  }
}
