import 'package:flutter/material.dart';

import '../../services/admin_auth_service.dart';
import '../../theme.dart';
import '../growth/growth_page.dart';
import '../inactive/inactive_page.dart';
import '../overview/overview_page.dart';

class _MenuItem {
  final String label;
  final IconData ikon;
  const _MenuItem(this.label, this.ikon);
}

const _menu = [
  _MenuItem('Overview', Icons.dashboard_outlined),
  _MenuItem('Pengguna Online', Icons.sensors),
  _MenuItem('Pengguna Tidak Aktif', Icons.person_off_outlined),
  _MenuItem('Pertumbuhan Pengguna', Icons.trending_up),
];

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  final _auth = AdminAuthService();
  int _index = 0;

  Widget _halaman() {
    switch (_index) {
      case 0:
        return const OverviewPage();
      case 2:
        return const InactivePage();
      case 3:
        return const GrowthPage();
      default:
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: warnaBorder.withValues(alpha: 0.25)),
          ),
          child: Center(
            child: Text('Konten halaman ini menyusul', style: teks(size: 12)),
          ),
        );
    }
  }

  Widget _konten() {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _menu[_index].label,
            style: teks(size: 22, weight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          Expanded(child: _halaman()),
        ],
      ),
    );
  }

  Sidebar _sidebar({bool drawer = false}) {
    return Sidebar(
      index: _index,
      email: _auth.currentUser?.email ?? '-',
      onPilih: (i) {
        if (drawer) Navigator.pop(context);
        setState(() => _index = i);
      },
      onLogout: _auth.logout,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.of(context).size.width;

    if (lebar >= 900) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(width: 250, child: _sidebar()),
            Expanded(child: _konten()),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: warnaLatar,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: const IconThemeData(color: warnaUtama),
        title: Text('FinMate', style: teks(size: 18, weight: FontWeight.w700)),
      ),
      drawer: Drawer(
        backgroundColor: warnaUtama,
        child: _sidebar(drawer: true),
      ),
      body: _konten(),
    );
  }
}

class Sidebar extends StatelessWidget {
  final int index;
  final String email;
  final ValueChanged<int> onPilih;
  final VoidCallback onLogout;

  const Sidebar({
    super.key,
    required this.index,
    required this.email,
    required this.onPilih,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: warnaUtama,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Image.asset(
                      'assets/images/logos/main-logo.png',
                      width: 28,
                      height: 28,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FinMate',
                        style: teks(
                          size: 18,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Dashboard Admin',
                        style: teks(size: 10.5, color: Colors.white70),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),
              for (var i = 0; i < _menu.length; i++)
                _ItemMenu(
                  item: _menu[i],
                  aktif: i == index,
                  onTap: () => onPilih(i),
                ),
              const Spacer(),
              Text(
                email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: teks(size: 11, color: Colors.white70),
              ),
              const SizedBox(height: 10),
              _ItemMenu(
                item: const _MenuItem('Logout', Icons.logout),
                aktif: false,
                onTap: onLogout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemMenu extends StatelessWidget {
  final _MenuItem item;
  final bool aktif;
  final VoidCallback onTap;

  const _ItemMenu({
    required this.item,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: aktif
            ? Colors.white.withValues(alpha: 0.14)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(item.ikon, size: 20, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: teks(
                      size: 13,
                      weight: aktif ? FontWeight.w600 : FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
