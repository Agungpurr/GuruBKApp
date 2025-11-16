import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import 'guru_home_page.dart';
import 'guru_data_page.dart';
import 'guru_profile_page.dart';

class GuruDashboard extends StatefulWidget {
  final UserModel user;
  const GuruDashboard({Key? key, required this.user}) : super(key: key);

  @override
  State<GuruDashboard> createState() => _GuruDashboardState();
}

class _GuruDashboardState extends State<GuruDashboard> {
  int _selectedIndex = 0;
  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      GuruHomePage(user: widget.user),
      GuruDataPage(user: widget.user),
      GuruProfilePage(user: widget.user),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storage),
            label: 'Data Tes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
