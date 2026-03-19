import 'package:flutter/material.dart';
import '../logic/game_state.dart';

class LeaderboardScreen extends StatelessWidget {
  final GameState gameState;

  const LeaderboardScreen({super.key, required this.gameState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: ListenableBuilder(
        listenable: gameState,
        builder: (context, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildRankItem('Easy', gameState.bestTimeEasy),
              _buildRankItem('Medium', gameState.bestTimeMedium),
              _buildRankItem('Hard', gameState.bestTimeHard),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRankItem(String level, int? bestTime) {
    String timeStr = 'Not completed yet';
    if (bestTime != null) {
      final m = bestTime ~/ 60;
      final s = bestTime % 60;
      timeStr = m > 0 ? '${m}m ${s}s' : '${s}s';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.emoji_events, color: Colors.amber, size: 32),
        title: Text(level, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Text(timeStr, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
