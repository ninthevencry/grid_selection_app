import 'package:flutter/material.dart';
import '../logic/game_state.dart';

class SettingsScreen extends StatelessWidget {
  final GameState gameState;

  const SettingsScreen({super.key, required this.gameState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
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
              const Text(
                'Difficulty Level',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SegmentedButton<Difficulty>(
                segments: const [
                  ButtonSegment(value: Difficulty.easy, label: Text('Easy')),
                  ButtonSegment(value: Difficulty.medium, label: Text('Medium')),
                  ButtonSegment(value: Difficulty.hard, label: Text('Hard')),
                ],
                selected: {gameState.difficulty},
                onSelectionChanged: (Set<Difficulty> selection) {
                  gameState.setDifficulty(selection.first);
                },
              ),
              const SizedBox(height: 32),
              const Text(
                'Game Rules',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Enforce Operator Precedence'),
                subtitle: const Text('When ON, evaluates × and ÷ before + and −'),
                value: gameState.enforcePrecedence,
                onChanged: (bool value) {
                  gameState.setEnforcePrecedence(value);
                },
                contentPadding: EdgeInsets.zero,
              ),
              SwitchListTile(
                title: const Text('Show running calculation'),
                subtitle: const Text('Shows the current sum value of the formula'),
                value: gameState.showRunningCalculation,
                onChanged: (bool value) {
                  gameState.setShowRunningCalculation(value);
                },
                contentPadding: EdgeInsets.zero,
              ),
            ],
          );
        },
      ),
    );
  }
}
