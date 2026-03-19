import 'package:flutter_test/flutter_test.dart';
import 'package:grid_selection_app/logic/game_state.dart';

void main() {
  group('GameState logic', () {
    test('Initialization with default Medium difficulty', () {
      final state = GameState();
      
      expect(state.gridNumbers.length, 24);
      expect(state.targetNumbers.length, 4);
      expect(state.selections.length, 0);
      expect(state.enforcePrecedence, true);
    });

    test('Clicking a number square', () {
      final state = GameState();
      // Click at row 0, col 0 (a number)
      state.handleSquareClick(0, 0);
      expect(state.selections.length, 1);
      
      // Click at row 0, col 0 again should not duplicate
      state.handleSquareClick(0, 0);
      expect(state.selections.length, 1);
      
      // Should not be able to click a number now, needs an operator
      state.handleSquareClick(0, 1);
      expect(state.selections.length, 1);
      
      // Click an operator
      state.handleSquareClick(0, 4);
      expect(state.selections.length, 2);
      expect(state.selections[1].value, '+');
    });
    
    test('Operator Precedence - True vs False', () {
      final state = GameState();
      
      // We can manually add selections to test the logic exactly:
      // 2 + 3 * 4
      state.selections.addAll([
        Selection(row: 0, col: 0, value: '2'),
        Selection(row: 0, col: 4, value: '+'),
        Selection(row: 1, col: 0, value: '3'),
        Selection(row: 2, col: 4, value: '×'),
        Selection(row: 2, col: 0, value: '4'),
      ]);

      // When True (standard math precedence) -> 2 + (3 * 4) = 14
      state.setEnforcePrecedence(true);
      expect(state.getRunningResult(), '= 14');

      // When False (left-to-right) -> (2 + 3) * 4 = 20
      state.setEnforcePrecedence(false);
      expect(state.getRunningResult(), '= 20');
    });
  });
}
