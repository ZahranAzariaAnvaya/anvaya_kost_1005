import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/kos_provider.dart';
import '../services/auth_service.dart';
import 'daftar_kamar_page.dart';
import 'dashboard_page.dart';
import 'pengaturan_page.dart';

/// Wadah utama aplikasi dengan navigasi 3 tab: Kamar, Dashboard, dan Profil.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.akun});

  final AkunPengelola? akun;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _indeksTab = 0;

  @override
  void initState() {
    super.initState();
    // Muat data awal API dan SQLite sekali setelah frame pertama terpasang.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final kos = context.read<KosProvider>();
      if (kos.daftarKamar.isEmpty && !kos.sedangMemuat) {
        kos.muatAwal();
      }
    });
  }

  void _pilihTab(int indeks) {
    setState(() {
      _indeksTab = indeks;
    });
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;

    return Scaffold(
      // IndexedStack menjaga posisi scroll dan state tiap tab tetap hidup saat berpindah tab.
      body: IndexedStack(
        index: _indeksTab,
        children: [
          const DaftarKamarPage(),
          DashboardPage(onBukaTabKamar: () => _pilihTab(0)),
          PengaturanPage(akun: widget.akun),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: warna.outlineVariant, width: 1),
          ),
        ),
        child: NavigationBar(
          height: 68,
          selectedIndex: _indeksTab,
          onDestinationSelected: _pilihTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.bed_outlined),
              selectedIcon: Icon(Icons.bed),
              label: 'Kamar',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
