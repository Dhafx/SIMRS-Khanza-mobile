import 'package:flutter/material.dart';
import 'rawat_jalan_page.dart';
import 'rawat_inap_page.dart';
import 'CekStokObatPage.dart';
import '../login.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ignore: camel_case_types
class homeedokter extends StatelessWidget {
  final String kdDokter;
  final String namaDokter;

  const homeedokter({
    super.key,
    required this.kdDokter,
    required this.namaDokter,
  });

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: Colors.white,
          title: const Text(
            'Dashboard Dokter',
            style: TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_none, color: Colors.black87),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.black87),
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                Navigator.pushAndRemoveUntil(
                  // ignore: use_build_context_synchronously
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= 600;

            return SingleChildScrollView(
              padding: EdgeInsets.all(isTablet ? 32 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(isTablet),
                  const SizedBox(height: 25),
                  Text(
                    'Menu Utama',
                    style: TextStyle(
                      fontSize: isTablet ? 22 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildMainMenu(context, isTablet),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderCard(bool isTablet) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF3B82F6), Color(0xFF60A5FA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.blue.withOpacity(.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white30, width: 2),
            ),
            child: CircleAvatar(
              radius: isTablet ? 42 : 34,
              backgroundImage: const AssetImage("assets/images/doctor.png"),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Selamat Datang",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: isTablet ? 16 : 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  namaDokter,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTablet ? 24 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Semoga harimu menyenangkan ✨",
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainMenu(BuildContext context, bool isTablet) {
    final screenWidth = MediaQuery.of(context).size.width;

    double itemWidth;

    if (screenWidth >= 1200) {
      itemWidth = (screenWidth - 220) / 6;
    } else if (screenWidth >= 700) {
      itemWidth = (screenWidth - 120) / 3;
    } else {
      itemWidth = (screenWidth - 60) / 2;
    }

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        SizedBox(
          width: itemWidth,
          child: _modernMenuCard(
            context,
            title: "IGD",
            subtitle: "Pasien IGD",
            icon: Icons.local_hospital_outlined,
            iconColor: Colors.blue,
            badgeColor: Colors.blue,
            cardColor: const Color(0xFFE8F1FF),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RawatJalanPage(kdDokter: kdDokter),
                ),
              );
            },
          ),
        ),

        SizedBox(
          width: itemWidth,
          child: _modernMenuCard(
            context,
            title: "Rawat Jalan",
            subtitle: "Pasien Rawat Jalan",
            icon: Icons.local_hospital_outlined,
            iconColor: Colors.blue,
            badgeColor: Colors.blue,
            cardColor: const Color(0xFFE8F1FF),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RawatJalanPage(kdDokter: kdDokter),
                ),
              );
            },
          ),
        ),

        SizedBox(
          width: itemWidth,
          child: _modernMenuCard(
            context,
            title: "Rawat Inap",
            subtitle: "Pasien Rawat Inap",
            icon: Icons.bed_outlined,
            iconColor: Colors.green,
            badgeColor: Colors.green,
            cardColor: const Color(0xFFEAFBF1),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RawatInapPage(kdDokter: kdDokter),
                ),
              );
            },
          ),
        ),

        SizedBox(
          width: itemWidth,
          child: _modernMenuCard(
            context,
            title: "Stok Obat",
            subtitle: "Cek Ketersediaan Obat",
            icon: Icons.medication_outlined,
            iconColor: Colors.orange,
            badgeColor: Colors.orange,
            cardColor: const Color(0xFFFFF4E5),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CekStokObatPage()),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _modernMenuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color badgeColor,
    required Color cardColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                // ignore: deprecated_member_use
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),

            const SizedBox(height: 18),

            Text(
              title,
              maxLines: 2,
              softWrap: true,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),

            const SizedBox(height: 4),

            Text(
              subtitle,
              maxLines: 3,
              softWrap: true,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "Menu",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
