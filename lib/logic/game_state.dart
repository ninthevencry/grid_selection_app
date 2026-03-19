import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Difficulty { easy, medium, hard }

class GridSquareData {
  final int number;
  final bool isVisible;

  GridSquareData({required this.number, required this.isVisible});

  GridSquareData copyWith({int? number, bool? isVisible}) {
    return GridSquareData(
      number: number ?? this.number,
      isVisible: isVisible ?? this.isVisible,
    );
  }
}

class Selection {
  final int row;
  final int col;
  final String value;

  Selection({required this.row, required this.col, required this.value});
}

class GameState extends ChangeNotifier {
  Difficulty difficulty = Difficulty.medium;
  bool enforcePrecedence = true;
  bool showRunningCalculation = true;

  List<GridSquareData> gridNumbers = [];
  List<int> targetNumbers = [];
  List<Selection> selections = [];
  List<int> matchedTargetIndices = [];

  bool isGameWon = false;
  DateTime? startTime;
  Duration completionTime = Duration.zero;

  String? errorMessage;

  bool isRevealing = false;
  int revealCount = 0;

  int? bestTimeEasy;
  int? bestTimeMedium;
  int? bestTimeHard;

  final int maxSelections = 5;
  final List<String> operators = ['+', '-', '×', '÷'];

  GameState() {
    _initGame();
    _loadBestTimes();
  }

  Future<void> _loadBestTimes() async {
    final prefs = await SharedPreferences.getInstance();
    bestTimeEasy = prefs.getInt('best_easy');
    bestTimeMedium = prefs.getInt('best_medium');
    bestTimeHard = prefs.getInt('best_hard');
    notifyListeners();
  }

  int get maxReveals {
    switch (difficulty) {
      case Difficulty.easy: return 3;
      case Difficulty.medium: return 2;
      case Difficulty.hard: return 1;
    }
  }

  void setDifficulty(Difficulty v) {
    if (difficulty == v) return;
    difficulty = v;
    _initGame();
  }

  void setEnforcePrecedence(bool v) {
    if (enforcePrecedence == v) return;
    enforcePrecedence = v;
    notifyListeners();
  }

  void setShowRunningCalculation(bool v) {
    if (showRunningCalculation == v) return;
    showRunningCalculation = v;
    notifyListeners();
  }

  void resetSelections() {
    if (isRevealing) return;
    selections.clear();
    errorMessage = null;
    notifyListeners();
  }

  void revealBoard() async {
    if (isRevealing || revealCount >= maxReveals || isGameWon) return;
    isRevealing = true;
    revealCount++;
    notifyListeners();
    
    await Future.delayed(const Duration(seconds: 5));
    
    isRevealing = false;
    notifyListeners();
  }

  void playAgain() {
    _initGame();
  }

  void _initGame() {
    gridNumbers.clear();
    targetNumbers.clear();
    selections.clear();
    matchedTargetIndices.clear();
    isGameWon = false;
    errorMessage = null;
    isRevealing = false;
    revealCount = 0;
    startTime = DateTime.now();
    completionTime = Duration.zero;

    final random = Random();

    int maxGridNum;
    if (difficulty == Difficulty.easy) {
      maxGridNum = 50;
    } else if (difficulty == Difficulty.medium) {
      maxGridNum = 100;
    } else {
      maxGridNum = 200;
    }

    List<int> allNumbers = List.generate(maxGridNum, (i) => i + 1);
    allNumbers.shuffle(random);

    // Guaranteed small numbers 1-10
    List<int> smallNumbers = allNumbers.where((n) => n >= 1 && n <= 10).toList();
    List<int> otherNumbers = allNumbers.where((n) => n > 10).toList();

    int guaranteedCount = min(5, smallNumbers.length);
    List<int> guaranteedSmall = smallNumbers.take(guaranteedCount).toList();

    List<int> remaining = [
      ...smallNumbers.skip(guaranteedCount),
      ...otherNumbers,
    ];
    remaining.shuffle(random);

    List<int> currentGridNumbers = [
      ...guaranteedSmall,
      ...remaining.take(24 - guaranteedCount)
    ];
    currentGridNumbers.shuffle(random);

    // Generate Achievable Target numbers
    Set<int> achievableTargets = {};
    int attempts = 0;
    while (achievableTargets.length < 50 && attempts < 2000) {
      attempts++;
      int i1 = random.nextInt(24);
      int i2 = random.nextInt(24);
      while (i2 == i1) { i2 = random.nextInt(24); }
      int i3 = random.nextInt(24);
      while (i3 == i1 || i3 == i2) { i3 = random.nextInt(24); }

      int num1 = currentGridNumbers[i1];
      int num2 = currentGridNumbers[i2];
      int num3 = currentGridNumbers[i3];

      String op1 = operators[random.nextInt(4)];
      String op2 = operators[random.nextInt(4)];

      int? res = _calculate(num1, op1, num2, op2, num3);
      if (res != null && res > 0) {
        achievableTargets.add(res);
      }
    }

    List<int> validTargets = achievableTargets.toList()..sort();
    List<int> pickedTargets = [];
    
    List<List<int>> ranges;
    if (difficulty == Difficulty.easy) {
      ranges = [[1, 50], [51, 100], [101, 150], [151, 250]];
    } else if (difficulty == Difficulty.medium) {
      ranges = [[1, 100], [101, 250], [251, 400], [401, 1000]];
    } else {
      ranges = [[100, 250], [251, 500], [501, 1000], [1001, 5000]];
    }

    for (var range in ranges) {
      var inRange = validTargets.where((t) => t >= range[0] && t <= range[1] && !pickedTargets.contains(t)).toList();
      if (inRange.isNotEmpty) {
        inRange.shuffle(random);
        pickedTargets.add(inRange.first);
      } else {
        var unused = validTargets.where((t) => !pickedTargets.contains(t)).toList();
        if (unused.isNotEmpty) {
           unused.shuffle(random);
           pickedTargets.add(unused.first);
        } else {
           pickedTargets.add(random.nextInt(100) + 1);
        }
      }
    }
    
    pickedTargets.sort();
    targetNumbers = pickedTargets;

    // Assign visibility
    List<bool> visibility = List.generate(24, (i) => i < 12);
    visibility.shuffle(random);

    for (int i = 0; i < 24; i++) {
      gridNumbers.add(GridSquareData(
        number: currentGridNumbers[i],
        isVisible: visibility[i],
      ));
    }

    notifyListeners();
  }

  bool isSelected(int row, int col) {
    return selections.any((s) => s.row == row && s.col == col);
  }

  bool get shouldSelectOperator => selections.length % 2 == 1;

  void handleSquareClick(int row, int col) {
    if (isGameWon || isRevealing) return;
    if (isSelected(row, col)) return;
    if (selections.length >= maxSelections) return;

    bool isOperator = (col == 4 && row < 4);

    if (shouldSelectOperator && !isOperator) return;
    if (!shouldSelectOperator && isOperator) return;

    String value;
    if (isOperator) {
      value = operators[row];
    } else {
      value = gridNumbers[row * 4 + col].number.toString();
    }

    selections.add(Selection(row: row, col: col, value: value));

    if (!_isValidMath()) {
      selections.removeLast();
      errorMessage = "Only whole numbers are allowed";
      notifyListeners();
      return;
    }

    errorMessage = null;
    notifyListeners();
  }

  bool _isValidMath() {
    if (selections.length < 3) return true;
    int num1 = int.parse(selections[0].value);
    String op1 = selections[1].value;
    int num2 = int.parse(selections[2].value);
    
    if (selections.length == 3 || selections.length == 4) {
      if (_applyOp(num1, op1, num2) == null) return false;
      return true;
    }
    
    if (selections.length == 5) {
      String op2 = selections[3].value;
      int num3 = int.parse(selections[4].value);
      return _calculate(num1, op1, num2, op2, num3) != null;
    }
    
    return true;
  }

  void submit() {
    if (isRevealing) return;
    if (selections.length != maxSelections) return;

    int num1 = int.parse(selections[0].value);
    String op1 = selections[1].value;
    int num2 = int.parse(selections[2].value);
    String op2 = selections[3].value;
    int num3 = int.parse(selections[4].value);

    int? result = _calculate(num1, op1, num2, op2, num3);
    if (result == null) return;

    int matchedIndex = targetNumbers.indexWhere((t) => t == result);
    if (matchedIndex != -1 && !matchedTargetIndices.contains(matchedIndex)) {
      matchedTargetIndices.add(matchedIndex);

      if (matchedTargetIndices.length == 4) {
        if (startTime != null) {
          completionTime = DateTime.now().difference(startTime!);
          _checkAndSaveBestTime(completionTime.inSeconds);
        }
        isGameWon = true;
      }
    }

    selections.clear();
    notifyListeners();
  }

  Future<void> _checkAndSaveBestTime(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    if (difficulty == Difficulty.easy) {
      if (bestTimeEasy == null || seconds < bestTimeEasy!) {
        bestTimeEasy = seconds;
        await prefs.setInt('best_easy', seconds);
      }
    } else if (difficulty == Difficulty.medium) {
      if (bestTimeMedium == null || seconds < bestTimeMedium!) {
        bestTimeMedium = seconds;
        await prefs.setInt('best_medium', seconds);
      }
    } else {
      if (bestTimeHard == null || seconds < bestTimeHard!) {
        bestTimeHard = seconds;
        await prefs.setInt('best_hard', seconds);
      }
    }
    notifyListeners();
  }

  int? _calculate(int num1, String op1, int num2, String op2, int num3) {
    if (!enforcePrecedence) {
      int? left = _applyOp(num1, op1, num2);
      if (left == null) return null;
      return _applyOp(left, op2, num3);
    }

    bool op1High = op1 == '×' || op1 == '÷';
    bool op2High = op2 == '×' || op2 == '÷';

    if (!op1High && op2High) {
      int? right = _applyOp(num2, op2, num3);
      if (right == null) return null;
      return _applyOp(num1, op1, right);
    } else {
      int? left = _applyOp(num1, op1, num2);
      if (left == null) return null;
      return _applyOp(left, op2, num3);
    }
  }

  int? _applyOp(int a, String op, int b) {
    switch (op) {
      case '+': return a + b;
      case '-': return a - b;
      case '×': return a * b;
      case '÷': 
        if (b == 0 || a % b != 0) return null;
        return a ~/ b;
      default: return null;
    }
  }

  String getRunningResult() {
    if (selections.isEmpty) return '';
    if (selections.length == 1) return '= ${selections[0].value}';
    if (selections.length == 2) return '= ${selections[0].value} ${selections[1].value}';
    
    int num1 = int.parse(selections[0].value);
    String op1 = selections[1].value;
    int num2 = int.parse(selections[2].value);

    if (selections.length == 3) {
      int? partialRes = _applyOp(num1, op1, num2);
      return partialRes != null ? '= $partialRes' : '';
    }
    
    if (selections.length == 4) {
      int? partialRes = _applyOp(num1, op1, num2);
      return partialRes != null ? '= $partialRes ${selections[3].value}' : '';
    }

    String op2 = selections[3].value;
    int num3 = int.parse(selections[4].value);

    int? res = _calculate(num1, op1, num2, op2, num3);
    return res != null ? '= $res' : '';
  }
}
