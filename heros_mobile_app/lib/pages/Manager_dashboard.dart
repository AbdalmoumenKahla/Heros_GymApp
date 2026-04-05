import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:heros_mobile_app/config/app_config.dart';
import 'package:http/http.dart' as http;
import 'package:heros_mobile_app/widgets/user_details_card.dart';

class ManagerDashboard extends StatefulWidget {
  const ManagerDashboard({
    super.key,
    required this.managerId,
    required this.token,
    this.managerName,
  });

  final int managerId;
  final String token;
  final String? managerName;

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  late Future<_ManagerDashboardData> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _loadDashboard();
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer ${widget.token}',
  };

  Future<_ManagerDashboardData> _loadDashboard() async {
    final responses = await Future.wait([
      http.get(AppConfig.apiUri('/users'), headers: _headers),
      http.get(AppConfig.apiUri('/programs'), headers: _headers),
      http.get(AppConfig.apiUri('/subscriptions'), headers: _headers),
    ]);

    for (final response in responses) {
      if (response.statusCode != 200) {
        throw Exception('Failed to load dashboard data: ${response.body}');
      }
    }

    final users = (jsonDecode(responses[0].body) as List)
        .cast<Map<String, dynamic>>();
    final programs = (jsonDecode(responses[1].body) as List)
        .cast<Map<String, dynamic>>();
    final subscriptions = (jsonDecode(responses[2].body) as List)
        .cast<Map<String, dynamic>>();

    return _ManagerDashboardData(
      users: users,
      programs: programs,
      subscriptions: subscriptions,
    );
  }

  Future<void> _refreshDashboard() async {
    setState(() {
      _dashboardFuture = _loadDashboard();
    });
    await _dashboardFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E27),
        title: Text(
          widget.managerName == null
              ? 'Manager Dashboard'
              : 'Manager Dashboard • ${widget.managerName}',
        ),
        leading: IconButton(
          icon: const Icon(Icons.logout, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: FutureBuilder<_ManagerDashboardData>(
        future: _dashboardFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Failed to load dashboard: ${snapshot.error}',
                style: const TextStyle(color: Colors.redAccent),
                textAlign: TextAlign.center,
              ),
            );
          }

          final data = snapshot.data!;

          return DefaultTabController(
            length: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                  child: Text(
                    'Manager ID: ${widget.managerId}',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildSummaryCard(
                        'Subscriptions',
                        data.subscriptions.length.toString(),
                      ),
                      _buildSummaryCard(
                        'Trainers',
                        data.trainers.length.toString(),
                      ),
                      _buildSummaryCard(
                        'Trainees',
                        data.trainees.length.toString(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const TabBar(
                  indicatorColor: Color(0xFF9333EA),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  tabs: [
                    Tab(text: 'Subscriptions'),
                    Tab(text: 'Trainers'),
                    Tab(text: 'Trainees'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildSubscriptionsTab(data),
                      _buildUsersTab(
                        users: data.trainers,
                        roleLabel: 'Trainer',
                        emptyMessage: 'No trainers found.',
                      ),
                      _buildUsersTab(
                        users: data.trainees,
                        roleLabel: 'Trainee',
                        emptyMessage: 'No trainees found.',
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _refreshDashboard,
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      label: const Text(
                        'Refresh',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(String label, String value) {
    return Container(
      width: 108,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111735),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTab({
    required List<Map<String, dynamic>> users,
    required String roleLabel,
    required String emptyMessage,
  }) {
    if (users.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 100),
          Center(
            child: Text(
              emptyMessage,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshDashboard,
      child: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: users.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return UserDetailsCard(
            user: users[index],
            roleLabel: roleLabel,
            leadingIcon: roleLabel == 'Trainer'
                ? Icons.fitness_center
                : Icons.person,
          );
        },
      ),
    );
  }

  Widget _buildSubscriptionsTab(_ManagerDashboardData data) {
    if (data.subscriptions.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          SizedBox(height: 100),
          Center(
            child: Text(
              'No subscriptions found.',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshDashboard,
      child: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: data.subscriptions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final subscription = data.subscriptions[index];
          final subscriberId = _toInt(subscription['subscriber_id']);
          final programId = _toInt(subscription['program_id']);
          final subscriber = data.usersById[subscriberId];
          final program = data.programsById[programId];
          final trainer = program == null
              ? null
              : data.usersById[_toInt(program['trainer_id'])];

          return Card(
            color: const Color(0xFF111735),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Colors.white12),
            ),
            child: ExpansionTile(
              iconColor: Colors.white,
              collapsedIconColor: Colors.white70,
              leading: const CircleAvatar(
                backgroundColor: Color(0xFF9333EA),
                child: Icon(Icons.subscriptions, color: Colors.white),
              ),
              title: Text(
                program == null
                    ? 'Program #$programId'
                    : (program['name']?.toString() ?? 'Program #$programId'),
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                '${subscriber?['name']?.toString() ?? 'Unknown subscriber'} • ${trainer?['name']?.toString() ?? 'Unknown trainer'}',
                style: const TextStyle(color: Colors.white70),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                _detailRow(
                  'Subscriber',
                  subscriber?['name']?.toString() ?? '-',
                ),
                _detailRow(
                  'Subscriber email',
                  subscriber?['email']?.toString() ?? '-',
                ),
                _detailRow('Trainer', trainer?['name']?.toString() ?? '-'),
                _detailRow(
                  'Trainer email',
                  trainer?['email']?.toString() ?? '-',
                ),
                _detailRow('Program', program?['name']?.toString() ?? '-'),
                _detailRow(
                  'Start date',
                  subscription['start_date']?.toString() ?? '-',
                ),
                _detailRow(
                  'End date',
                  subscription['end_date']?.toString() ?? '-',
                ),
              ],
            ),
          );
        },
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
            width: 110,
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

  int _toInt(dynamic value) =>
      value is num ? value.toInt() : int.parse(value.toString());
}

class _ManagerDashboardData {
  _ManagerDashboardData({
    required this.users,
    required this.programs,
    required this.subscriptions,
  });

  final List<Map<String, dynamic>> users;
  final List<Map<String, dynamic>> programs;
  final List<Map<String, dynamic>> subscriptions;

  Map<int, Map<String, dynamic>> get usersById => {
    for (final user in users) _toInt(user['id']): user,
  };

  Map<int, Map<String, dynamic>> get programsById => {
    for (final program in programs) _toInt(program['id']): program,
  };

  List<Map<String, dynamic>> get trainers =>
      users.where((user) => user['role']?.toString() == 'trainer').toList();

  List<Map<String, dynamic>> get trainees =>
      users.where((user) => user['role']?.toString() == 'subscriber').toList();

  int _toInt(dynamic value) =>
      value is num ? value.toInt() : int.parse(value.toString());
}
