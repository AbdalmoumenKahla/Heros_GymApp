import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:heros_mobile_app/config/app_config.dart';
import 'package:http/http.dart' as http;

class TraineeDashboard extends StatefulWidget {
  const TraineeDashboard({
    super.key,
    required this.traineeId,
    required this.token,
    this.traineeName,
  });

  final int traineeId;
  final String token;
  final String? traineeName;

  @override
  State<TraineeDashboard> createState() => _TraineeDashboardState();
}

class _TraineeDashboardState extends State<TraineeDashboard> {
  late Future<_TraineeDashboardData> _dashboardFuture;
  bool _subscribing = false;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _loadDashboard();
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer ${widget.token}',
  };

  Future<_TraineeDashboardData> _loadDashboard() async {
    final responses = await Future.wait([
      http.get(AppConfig.apiUri('/programs'), headers: _headers),
      http.get(AppConfig.apiUri('/users'), headers: _headers),
    ]);

    for (final response in responses) {
      if (response.statusCode != 200) {
        throw Exception('Failed to load dashboard data: ${response.body}');
      }
    }

    final programs = (jsonDecode(responses[0].body) as List)
        .cast<Map<String, dynamic>>();
    final users = (jsonDecode(responses[1].body) as List)
        .cast<Map<String, dynamic>>();

    return _TraineeDashboardData(programs: programs, users: users);
  }

  Future<void> _refreshDashboard() async {
    setState(() {
      _dashboardFuture = _loadDashboard();
    });
    await _dashboardFuture;
  }

  Future<void> _subscribe(Map<String, dynamic> program) async {
    if (_subscribing) return;

    setState(() {
      _subscribing = true;
    });

    try {
      final now = DateTime.now();
      final response = await http.post(
        AppConfig.apiUri('/subscriptions'),
        headers: _headers,
        body: jsonEncode({
          'subscriber_id': widget.traineeId,
          'program_id': _toInt(program['id']),
          'start_date': now.toIso8601String(),
          'end_date': now.add(const Duration(days: 30)).toIso8601String(),
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Subscribed to ${program['name']?.toString() ?? 'program'}',
            ),
          ),
        );
        await _refreshDashboard();
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Subscription failed: ${response.body}')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Network error: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _subscribing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E27),
        title: Text(
          widget.traineeName == null
              ? 'Trainee Dashboard'
              : 'Trainee Dashboard • ${widget.traineeName}',
        ),
        leading: IconButton(
          icon: const Icon(Icons.logout, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: FutureBuilder<_TraineeDashboardData>(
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
                'Failed to load programs: ${snapshot.error}',
                style: const TextStyle(color: Colors.redAccent),
                textAlign: TextAlign.center,
              ),
            );
          }

          final data = snapshot.data!;

          return RefreshIndicator(
            onRefresh: _refreshDashboard,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Trainee ID: ${widget.traineeId}',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  'Browse programs and subscribe to a plan that fits you.',
                  style: TextStyle(color: Colors.white.withOpacity(0.7)),
                ),
                const SizedBox(height: 24),
                Text(
                  'Available Programs',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                if (data.programs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(
                      child: Text(
                        'No programs available right now.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  )
                else
                  ...data.programs.map(
                    (program) => Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF111735),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFF9333EA),
                              child: Icon(
                                Icons.fitness_center,
                                color: Colors.white,
                              ),
                            ),
                            title: Text(
                              program['name']?.toString() ?? 'Program',
                              style: const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              'Trainer: ${_trainerNameForProgram(data, program)}',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              program['description']?.toString() ?? '',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton.icon(
                                onPressed: _subscribing
                                    ? null
                                    : () => _subscribe(program),
                                icon: const Icon(Icons.check_circle_outline),
                                label: const Text('Subscribe'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF9333EA),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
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

  String _trainerNameForProgram(
    _TraineeDashboardData data,
    Map<String, dynamic> program,
  ) {
    final trainerId = _toInt(program['trainer_id']);
    final trainer = data.usersById[trainerId];
    return trainer?['name']?.toString() ?? 'Unknown trainer';
  }

  int _toInt(dynamic value) =>
      value is num ? value.toInt() : int.parse(value.toString());
}

class _TraineeDashboardData {
  _TraineeDashboardData({required this.programs, required this.users});

  final List<Map<String, dynamic>> programs;
  final List<Map<String, dynamic>> users;

  Map<int, Map<String, dynamic>> get usersById => {
    for (final user in users) _toInt(user['id']): user,
  };

  int _toInt(dynamic value) =>
      value is num ? value.toInt() : int.parse(value.toString());
}
