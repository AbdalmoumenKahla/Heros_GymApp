import 'package:flutter/material.dart';

class UserDetailsCard extends StatelessWidget {
  const UserDetailsCard({
    super.key,
    required this.user,
    required this.roleLabel,
    this.leadingIcon = Icons.person,
    this.extraChildren = const [],
  });

  final Map<String, dynamic> user;
  final String roleLabel;
  final IconData leadingIcon;
  final List<Widget> extraChildren;

  @override
  Widget build(BuildContext context) {
    final name = user['name']?.toString() ?? 'Unknown';
    final email = user['email']?.toString() ?? '-';
    final id = user['id']?.toString() ?? '-';
    final createdAt = user['created_at']?.toString() ?? '-';
    final role = user['role']?.toString() ?? roleLabel;

    return Card(
      color: const Color(0xFF111735),
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Colors.white12),
      ),
      child: ExpansionTile(
        iconColor: Colors.white,
        collapsedIconColor: Colors.white70,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF9333EA),
          child: Icon(leadingIcon, color: Colors.white),
        ),
        title: Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '$roleLabel • $email',
          style: const TextStyle(color: Colors.white70),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          _detailRow('ID', id),
          _detailRow('Role', role),
          _detailRow('Email', email),
          _detailRow('Created', createdAt),
          ...extraChildren,
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
