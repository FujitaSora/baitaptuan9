// lib/sms_analyzer_app.dart
// Bài 5: SMS Analyzer - thống kê, lọc QC/OTP, xem OTP code

import 'package:flutter/material.dart';
import 'package:another_telephony/telephony.dart';
import 'package:permission_handler/permission_handler.dart';

class SmsAnalyzerApp extends StatelessWidget {
  const SmsAnalyzerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SMS Analyzer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.red, useMaterial3: true),
      home: const SmsAnalyzerHome(),
    );
  }
}

class SmsAnalyzerHome extends StatefulWidget {
  const SmsAnalyzerHome({super.key});

  @override
  State<SmsAnalyzerHome> createState() => _SmsAnalyzerHomeState();
}

class _SmsAnalyzerHomeState extends State<SmsAnalyzerHome>
    with SingleTickerProviderStateMixin {
  final Telephony telephony = Telephony.instance;
  List<SmsMessage> _allMessages = [];
  bool _isLoading = true;
  String _errorMsg = '';

  // Tab controller: Tổng quan | Theo SĐT | QC | OTP
  late TabController _tabController;

  // Filter by phone
  final TextEditingController _phoneFilterController = TextEditingController();
  String _phoneFilter = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initializePermissions();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _phoneFilterController.dispose();
    super.dispose();
  }

  Future<void> _initializePermissions() async {
    final statuses = await [Permission.sms, Permission.phone].request();
    if (statuses[Permission.sms]!.isGranted) {
      _loadMessages();
    } else {
      setState(() {
        _isLoading = false;
        _errorMsg = 'Vui lòng cấp quyền để đọc tin nhắn SMS!';
      });
    }
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);
    try {
      List<SmsMessage> messages = await telephony.getInboxSms(
        columns: [
          SmsColumn.ADDRESS,
          SmsColumn.BODY,
          SmsColumn.DATE,
          SmsColumn.TYPE,
        ],
        sortOrder: [OrderBy(SmsColumn.DATE, sort: Sort.DESC)],
      );
      setState(() {
        _allMessages = messages;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMsg = 'Lỗi: $e';
      });
    }
  }

  // Lọc QC: body bắt đầu bằng [QC]
  List<SmsMessage> get _adMessages => _allMessages
      .where((m) => (m.body ?? '').trimLeft().toUpperCase().startsWith('[QC]'))
      .toList();

  // Lọc OTP: có [OTP] + 6 chữ số
  List<SmsMessage> get _otpMessages => _allMessages
      .where((m) {
    final body = m.body ?? '';
    return RegExp(r'\[OTP\]', caseSensitive: false).hasMatch(body) &&
        RegExp(r'\d{6}').hasMatch(body);
  })
      .toList();

  // Lấy 6 chữ số OTP từ body
  String _extractOTP(String body) {
    final match = RegExp(r'\d{6}').firstMatch(body);
    return match?.group(0) ?? 'Không tìm thấy mã';
  }

  // Thống kê theo ngày
  Map<String, int> get _statsByDate {
    final Map<String, int> stats = {};
    for (final m in _allMessages) {
      if (m.date != null) {
        final dt = DateTime.fromMillisecondsSinceEpoch(m.date!);
        final key = '${dt.day.toString().padLeft(2,'0')}/${dt.month.toString().padLeft(2,'0')}/${dt.year}';
        stats[key] = (stats[key] ?? 0) + 1;
      }
    }
    // Sort by date
    final sorted = Map.fromEntries(
      stats.entries.toList()
        ..sort((a, b) {
          final pa = a.key.split('/');
          final pb = b.key.split('/');
          final da = DateTime(int.parse(pa[2]), int.parse(pa[1]), int.parse(pa[0]));
          final db = DateTime(int.parse(pb[2]), int.parse(pb[1]), int.parse(pb[0]));
          return db.compareTo(da);
        }),
    );
    return sorted;
  }

  // Thống kê theo tháng
  Map<String, int> get _statsByMonth {
    final Map<String, int> stats = {};
    for (final m in _allMessages) {
      if (m.date != null) {
        final dt = DateTime.fromMillisecondsSinceEpoch(m.date!);
        final key = '${dt.month.toString().padLeft(2,'0')}/${dt.year}';
        stats[key] = (stats[key] ?? 0) + 1;
      }
    }
    return stats;
  }

  // Lọc theo SĐT
  List<SmsMessage> get _filteredByPhone => _phoneFilter.isEmpty
      ? []
      : _allMessages
      .where((m) => (m.address ?? '').contains(_phoneFilter))
      .toList();

  String _formatDate(int? ms) {
    if (ms == null) return '';
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMsg.isNotEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('SMS Analyzer'), backgroundColor: Colors.red, foregroundColor: Colors.white),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(_errorMsg, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _initializePermissions, child: const Text('Thử lại')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('SMS Analyzer'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadMessages),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: 'Tổng quan (${_allMessages.length})'),
            const Tab(text: 'Theo SĐT'),
            Tab(text: 'QC (${_adMessages.length})'),
            Tab(text: 'OTP (${_otpMessages.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildFilterByPhoneTab(),
          _buildAdTab(),
          _buildOtpTab(),
        ],
      ),
    );
  }

  // Tab 1: Tổng quan
  Widget _buildOverviewTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Tổng số
        Card(
          color: Colors.red.shade50,
          child: ListTile(
            leading: const Icon(Icons.sms, color: Colors.red, size: 36),
            title: const Text('Tổng số tin nhắn nhận được'),
            subtitle: Text(
              '${_allMessages.length} tin nhắn',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
            ),
          ),
        ),
        Card(
          color: Colors.orange.shade50,
          child: ListTile(
            leading: const Icon(Icons.campaign, color: Colors.orange, size: 36),
            title: const Text('Tin nhắn quảng cáo [QC]'),
            subtitle: Text('${_adMessages.length} tin nhắn',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange)),
          ),
        ),
        Card(
          color: Colors.green.shade50,
          child: ListTile(
            leading: const Icon(Icons.lock, color: Colors.green, size: 36),
            title: const Text('Mã OTP'),
            subtitle: Text('${_otpMessages.length} tin nhắn',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Thống kê theo ngày:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        ..._statsByDate.entries.take(10).map((e) => ListTile(
          dense: true,
          leading: const Icon(Icons.calendar_today, size: 18),
          title: Text(e.key),
          trailing: Chip(
            label: Text('${e.value} tin'),
            backgroundColor: Colors.red.shade100,
          ),
        )),
        const SizedBox(height: 16),
        const Text('Thống kê theo tháng:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        ..._statsByMonth.entries.map((e) => ListTile(
          dense: true,
          leading: const Icon(Icons.date_range, size: 18),
          title: Text('Tháng ${e.key}'),
          trailing: Chip(
            label: Text('${e.value} tin'),
            backgroundColor: Colors.blue.shade100,
          ),
        )),
      ],
    );
  }

  // Tab 2: Lọc theo SĐT
  Widget _buildFilterByPhoneTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _phoneFilterController,
                  decoration: const InputDecoration(
                    hintText: 'Nhập số điện thoại để lọc',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  onChanged: (v) => setState(() => _phoneFilter = v.trim()),
                ),
              ),
            ],
          ),
        ),
        if (_phoneFilter.isEmpty)
          const Expanded(
            child: Center(child: Text('Nhập số điện thoại để xem tin nhắn từ số đó.')),
          )
        else if (_filteredByPhone.isEmpty)
          const Expanded(
            child: Center(child: Text('Không có tin nhắn từ số này.')),
          )
        else
          Expanded(
            child: ListView.separated(
              itemCount: _filteredByPhone.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final m = _filteredByPhone[i];
                return ListTile(
                  title: Text(m.body ?? ''),
                  subtitle: Text(_formatDate(m.date)),
                );
              },
            ),
          ),
      ],
    );
  }

  // Tab 3: Quảng cáo
  Widget _buildAdTab() {
    if (_adMessages.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.campaign, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Không có tin nhắn quảng cáo.'),
          ],
        ),
      );
    }
    return ListView.separated(
      itemCount: _adMessages.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final m = _adMessages[i];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.orange.shade100,
            child: const Icon(Icons.campaign, color: Colors.orange),
          ),
          title: Text(m.body ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text('Từ: ${m.address ?? ''} • ${_formatDate(m.date)}'),
        );
      },
    );
  }

  // Tab 4: OTP - khi nhấn hiện mã 6 số
  Widget _buildOtpTab() {
    if (_otpMessages.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_clock, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Không có tin nhắn OTP.'),
          ],
        ),
      );
    }
    return ListView.separated(
      itemCount: _otpMessages.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final m = _otpMessages[i];
        final otpCode = _extractOTP(m.body ?? '');
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.green.shade100,
            child: const Icon(Icons.lock, color: Colors.green),
          ),
          title: Text(m.body ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: Text('Từ: ${m.address ?? ''} • ${_formatDate(m.date)}'),
          trailing: const Icon(Icons.touch_app, color: Colors.green),
          onTap: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Row(
                  children: [
                    Icon(Icons.lock_open, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Mã OTP'),
                  ],
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      otpCode,
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 8,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Từ: ${m.address ?? ''}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Đóng'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}