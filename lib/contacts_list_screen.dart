// lib/contacts_list_screen.dart
// Bài 2 & 3: Danh sách danh bạ từ SQLite
// Bài 4: Thêm xóa/sửa + tìm kiếm

import 'package:flutter/material.dart';
import 'db_helper.dart';
import 'add_contact_screen.dart';

class ContactsListScreen extends StatefulWidget {
  final bool advancedMode; // true = Bài 4 (có xóa/sửa/search)

  const ContactsListScreen({super.key, this.advancedMode = false});

  @override
  State<ContactsListScreen> createState() => _ContactsListScreenState();
}

class _ContactsListScreenState extends State<ContactsListScreen> {
  List<Map<String, dynamic>> _contacts = [];
  List<Map<String, dynamic>> _filteredContacts = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadContacts({String? search}) async {
    setState(() => _isLoading = true);
    final contacts = await DBHelper().getContacts(search: search);
    setState(() {
      _contacts = contacts;
      _filteredContacts = contacts;
      _isLoading = false;
    });
  }

  void _onSearchChanged(String value) {
    _loadContacts(search: value);
  }

  Future<void> _deleteContact(int id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa "$name" không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DBHelper().deleteContact(id);
      _loadContacts();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã xóa "$name"')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _showSearch && widget.advancedMode
            ? TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Tìm theo tên hoặc số điện thoại...',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
          ),
          style: const TextStyle(color: Colors.white),
          onChanged: _onSearchChanged,
        )
            : Text(widget.advancedMode ? 'Danh bạ (Bài 4)' : 'Danh bạ'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          if (widget.advancedMode)
            IconButton(
              icon: Icon(_showSearch ? Icons.search_off : Icons.search),
              onPressed: () {
                setState(() {
                  _showSearch = !_showSearch;
                  if (!_showSearch) {
                    _searchController.clear();
                    _loadContacts();
                  }
                });
              },
            ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => const AddContactScreen()),
              );
              if (result == true) _loadContacts();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _contacts.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.contacts, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              _searchController.text.isNotEmpty
                  ? 'Không tìm thấy kết quả.'
                  : 'Không có danh bạ nào.\nNhấn + để thêm mới.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      )
          : ListView.separated(
        itemCount: _contacts.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final contact = _contacts[index];
          final name = contact['name'] ?? 'Không có tên';
          final phone = contact['phone'] ?? 'Không có số';
          final email = contact['email'] ?? '';
          final avatarData = contact['avatar'];

          return ListTile(
            leading: avatarData != null
                ? CircleAvatar(
              backgroundImage: MemoryImage(avatarData),
            )
                : CircleAvatar(
              backgroundColor: Colors.orange.shade100,
              child: Text(
                name[0].toUpperCase(),
                style: TextStyle(
                  color: Colors.orange.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              email.isNotEmpty ? '$phone\n$email' : phone,
            ),
            isThreeLine: email.isNotEmpty,
            // Bài 4: swipe to delete + edit button
            trailing: widget.advancedMode
                ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  onPressed: () async {
                    final result = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddContactScreen(contact: contact),
                      ),
                    );
                    if (result == true) _loadContacts();
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteContact(contact['id'], name),
                ),
              ],
            )
                : null,
          );
        },
      ),
    );
  }
}