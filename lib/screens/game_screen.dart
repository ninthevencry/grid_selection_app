import 'package:flutter/material.dart';
import '../logic/game_state.dart';
import '../widgets/grid_square.dart';
import 'settings_screen.dart';
import 'leaderboard_screen.dart';

class GameScreen extends StatelessWidget {
  final GameState gameState;

  const GameScreen({super.key, required this.gameState});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: gameState,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: Colors.blueGrey.shade50,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text('Grid Selection', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                icon: const Icon(Icons.leaderboard, color: Colors.amber),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => LeaderboardScreen(gameState: gameState)),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.black87),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SettingsScreen(gameState: gameState)),
                  );
                },
              ),
            ],
          ),
          body: SafeArea(
            child: gameState.isGameWon ? _buildWinScreen(context) : _buildGameScreen(context),
          ),
        );
      },
    );
  }

  Widget _buildWinScreen(BuildContext context) {
    final minutes = gameState.completionTime.inMinutes;
    final seconds = gameState.completionTime.inSeconds % 60;
    final timeStr = minutes > 0 ? '${minutes}m ${seconds}s' : '${seconds}s';

    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        margin: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 10))
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'You Win!',
              style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 16),
            Text(
              'Completion Time: $timeStr',
              style: const TextStyle(fontSize: 20, color: Colors.blueGrey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: gameState.playAgain,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                backgroundColor: Colors.blue.shade600,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('PLAY AGAIN', style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameScreen(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16.0),
          child: Text(
            'Select 5 squares to activate the GO button',
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
        ),
        if (gameState.errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              gameState.errorMessage!,
              style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 5 / 6.5,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 24, offset: const Offset(0, 12))
                  ],
                ),
                child: Column(
                  children: List.generate(6, (row) {
                    return Expanded(
                      child: Row(
                        children: List.generate(5, (col) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: _buildSquare(row, col),
                            ),
                          );
                        }),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(24),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Your Selections', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    bool filled = i < gameState.selections.length;
                    return Container(
                      width: 50,
                      height: 50,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: filled ? Colors.blue.shade100 : Colors.grey.shade50,
                        border: Border.all(
                          color: filled ? Colors.blue.shade400 : Colors.grey.shade300,
                          width: 2,
                          style: BorderStyle.solid,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          filled ? gameState.selections[i].value : '',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 24, // Fix layout shift
                  child: Text(
                    gameState.showRunningCalculation ? gameState.getRunningResult() : '',
                    style: const TextStyle(fontSize: 20, color: Colors.blueGrey, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSquare(int row, int col) {
    if (row == 5 && col < 4) {
      // Targets
      bool isMatched = gameState.matchedTargetIndices.contains(col);
      return GridSquare(
        text: gameState.targetNumbers[col].toString(),
        isTarget: true,
        isMatched: isMatched,
      );
    }

    if (col == 4 && row < 4) {
      // Operators
      bool selected = gameState.isSelected(row, col);
      bool isValid = gameState.shouldSelectOperator && !selected && gameState.selections.length < 5 && !gameState.isRevealing;
      
      return GridSquare(
        text: gameState.operators[row],
        isOperator: true,
        isSelected: selected,
        isDisabled: (!isValid && !selected) && !gameState.isRevealing,
        onTap: () => gameState.handleSquareClick(row, col),
      );
    }

    if (row == 4 && col == 4) {
      return Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: (gameState.isRevealing || gameState.revealCount >= gameState.maxReveals || gameState.isGameWon) 
                  ? null 
                  : gameState.revealBoard,
              child: Container(
                margin: const EdgeInsets.only(bottom: 2),
                decoration: BoxDecoration(
                  color: (gameState.isRevealing || gameState.revealCount >= gameState.maxReveals || gameState.isGameWon) 
                      ? Colors.grey.shade400 
                      : Colors.blue.shade500,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    'reveal (${gameState.maxReveals - gameState.revealCount})', 
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: gameState.isRevealing ? null : gameState.resetSelections,
              child: Container(
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: gameState.isRevealing ? Colors.grey.shade400 : Colors.orange.shade500,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text('reset', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (row == 5 && col == 4) {
      // GO
      bool isActive = gameState.selections.length == 5 && !gameState.isRevealing;
      return GestureDetector(
        onTap: isActive ? gameState.submit : null,
        child: Container(
          decoration: BoxDecoration(
            color: isActive ? Colors.green.shade500 : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Text('GO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
          ),
        ),
      );
    }

    // Numbers
    bool selected = gameState.isSelected(row, col);
    bool isValid = !gameState.shouldSelectOperator && !selected && gameState.selections.length < 5 && !gameState.isRevealing;
    var data = gameState.gridNumbers[row * 4 + col];
    bool showValue = selected || data.isVisible || gameState.isRevealing;

    return GridSquare(
      text: showValue ? data.number.toString() : '?',
      isSelected: selected,
      isDisabled: (!isValid && !selected) && !gameState.isRevealing,
      onTap: () => gameState.handleSquareClick(row, col),
    );
  }
}
