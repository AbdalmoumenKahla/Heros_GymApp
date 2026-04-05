import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:heros_mobile_app/config/app_config.dart';
import 'package:heros_mobile_app/widgets/user_details_card.dart';
import 'package:http/http.dart' as http;

class TrainerDashboard extends StatefulWidget {
  const TrainerDashboard({
    super.key,
    required this.trainerId,
    required this.token,
    this.trainerName,
  });

  final int trainerId;
  final String token;
  final String? trainerName;

  @override
  State<TrainerDashboard> createState() => _TrainerDashboardState();
}

class _TrainerDashboardState extends State<TrainerDashboard> {
  late Future<List<Map<String, dynamic>>> _traineesFuture;

  @override
  void initState() {
    super.initState();
    _traineesFuture = _fetchTrainees();
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer ${widget.token}',
  };

  Future<List<Map<String, dynamic>>> _fetchTrainees() async {
    final response = await http.get(
      AppConfig.apiUri('/users/trainer/${widget.trainerId}/subscribers'),
      headers: _headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load trainees: ${response.body}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw Exception('Unexpected trainees response format');
    }

    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> _refreshTrainees() async {
    setState(() {
      _traineesFuture = _fetchTrainees();
    });
    await _traineesFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E27),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E27),
        title: Text(
          widget.trainerName == null
              ? 'Trainer Dashboard'
              : 'Trainer Dashboard • ${widget.trainerName}',
        ),
        leading: IconButton(
          icon: const Icon(Icons.logout, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              'Trainer ID: ${widget.trainerId}',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              'Trainees assigned through your programs',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshTrainees,
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _traineesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        Text(
                          'Failed to load trainees: ${snapshot.error}',
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ],
                    );
                  }

                  final trainees = snapshot.data ?? [];

                  if (trainees.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(24),
                      children: const [
                        SizedBox(height: 120),
                        Center(
                          child: Text(
                            'No trainees found for this trainer yet.',
                            style: TextStyle(color: Colors.white70),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: trainees.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return UserDetailsCard(
                        user: trainees[index],
                        roleLabel: 'Trainee',
                        leadingIcon: Icons.person,
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
