import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/kos_provider.dart';
import 'daftar_kamar_page.dart';
import 'dashboard_page.dart';

/// Wadah utama aplikasi dengan navigasi tab: Kamar dan Dashboard.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _indeksTab = 0;

  @override
  void initState() {
    super.initState();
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
    return Scaffold(
      body: IndexedStack(
        index: _indeksTab,
        children: [
          const DaftarKamarPage(),
          DashboardPage(onBukaTabKamar: () => _pilihTab(0)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeksTab,
        onDestinationSelected: _pilihTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bed_outlined),
            selectedIcon: Icon(Icons.bed),
            label: 'Kamar',
          ),
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
        ],
      ),
    );
  }
}
