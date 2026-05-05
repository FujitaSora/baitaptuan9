// lib/main.dart
// Entry point - điều hướng đến tất cả 5 bài tập

import 'package:flutter/material.dart';
import 'sms_reader_app.dart';         // Bài 1
import 'contacts_reader_app.dart';    // Bài 1
import 'contacts_list_screen.dart';   // Bài 2 & 3
import 'sms_analyzer_app.dart';       // Bài 5
import 'db_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Seed dữ liệu mẫu SQLite khi khởi động
  await DBHelper().seedSampleData();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Multimedia App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const MainHomePage(),
    );
  }
}

class MainHomePage extends StatelessWidget {
  const MainHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Multimedia App'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Welcome to the Main App!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            _buildMenuCard(
              context,
              title: 'Bài 1: SMS Reader',
              subtitle: 'Đọc tin nhắn SMS từ thiết bị',
              icon: Icons.sms,
              color: Colors.teal,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SmsReaderApp()),
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuCard(
              context,
              title: 'Bài 1: Contacts Reader',
              subtitle: 'Đọc danh bạ từ thiết bị',
              icon: Icons.contacts,
              color: Colors.blue,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactsReaderApp()),
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuCard(
              context,
              title: 'Bài 2 & 3: Quản lý Danh Bạ',
              subtitle: 'Thêm danh bạ + lưu vào SQLite (có dữ liệu mẫu)',
              icon: Icons.person_add,
              color: Colors.orange,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactsListScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuCard(
              context,
              title: 'Bài 4: Quản lý Danh Bạ (Xóa/Sửa/Tìm kiếm)',
              subtitle: 'Thêm, sửa, xóa, tìm kiếm danh bạ trong SQLite',
              icon: Icons.manage_accounts,
              color: Colors.deepPurple,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactsListScreen(advancedMode: true)),
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuCard(
              context,
              title: 'Bài 5: SMS Analyzer',
              subtitle: 'Thống kê, lọc quảng cáo, OTP từ SMS',
              icon: Icons.analytics,
              color: Colors.red,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SmsAnalyzerApp()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(
      BuildContext context, {
        required String title,
        required String subtitle,
        required IconData icon,
        required Color color,
        required VoidCallback onTap,
      }) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}