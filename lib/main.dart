import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const TicTacToeApp());
}

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF0F172A);
    return MaterialApp(
      title: 'Tic Tac Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0B1020),
        useMaterial3: true,
        textTheme: const TextTheme(
          displaySmall: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
          titleLarge: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            height: 1.4,
          ),
        ),
      ),
      home: const TicTacToeHome(),
    );
  }
}

class TicTacToeHome extends StatefulWidget {
  const TicTacToeHome({super.key});

  @override
  State<TicTacToeHome> createState() => _TicTacToeHomeState();
}

class _TicTacToeHomeState extends State<TicTacToeHome> {
  static const _winPatterns = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  final _random = Random();
  List<String> _board = List.filled(9, '');
  String _currentPlayer = 'X';
  String? _winner;
  bool _vsComputer = true;
  bool _isComputerThinking = false;
  int _xWins = 0;
  int _oWins = 0;
  int _draws = 0;

  void _resetBoard({bool keepScore = true}) {
    setState(() {
      _board = List.filled(9, '');
      _currentPlayer = 'X';
      _winner = null;
      _isComputerThinking = false;
      if (!keepScore) {
        _xWins = 0;
        _oWins = 0;
        _draws = 0;
      }
    });
  }

  void _handleTap(int index) {
    if (_board[index].isNotEmpty || _winner != null || _isComputerThinking) {
      return;
    }
    setState(() {
      _board[index] = _currentPlayer;
    });
    _evaluateBoard();
    if (_winner == null) {
      _togglePlayer();
      _maybePlayComputerMove();
    }
  }

  void _togglePlayer() {
    _currentPlayer = _currentPlayer == 'X' ? 'O' : 'X';
  }

  void _evaluateBoard() {
    for (final pattern in _winPatterns) {
      final a = _board[pattern[0]];
      final b = _board[pattern[1]];
      final c = _board[pattern[2]];
      if (a.isNotEmpty && a == b && b == c) {
        setState(() {
          _winner = a;
          if (a == 'X') {
            _xWins++;
          } else {
            _oWins++;
          }
        });
        return;
      }
    }

    if (_board.every((cell) => cell.isNotEmpty)) {
      setState(() {
        _winner = 'Draw';
        _draws++;
      });
    }
  }

  void _maybePlayComputerMove() {
    if (!_vsComputer || _currentPlayer != 'O' || _winner != null) {
      return;
    }
    _isComputerThinking = true;
    Future.delayed(const Duration(milliseconds: 400), () {
      if (!mounted || _winner != null) {
        _isComputerThinking = false;
        return;
      }
      final move = _findBestMove();
      if (move != null) {
        setState(() {
          _board[move] = 'O';
        });
        _evaluateBoard();
        if (_winner == null) {
          _togglePlayer();
        }
      }
      setState(() {
        _isComputerThinking = false;
      });
    });
  }

  int? _findBestMove() {
    final empty = <int>[];
    for (var i = 0; i < _board.length; i++) {
      if (_board[i].isEmpty) empty.add(i);
    }
    if (empty.isEmpty) return null;

    int? winningMove = _findWinningMove('O');
    if (winningMove != null) return winningMove;

    int? blockingMove = _findWinningMove('X');
    if (blockingMove != null) return blockingMove;

    if (_board[4].isEmpty) return 4;

    final corners = [0, 2, 6, 8]..shuffle(_random);
    for (final corner in corners) {
      if (_board[corner].isEmpty) return corner;
    }

    empty.shuffle(_random);
    return empty.first;
  }

  int? _findWinningMove(String player) {
    for (final pattern in _winPatterns) {
      final cells = pattern.map((i) => _board[i]).toList();
      final countPlayer = cells.where((c) => c == player).length;
      final countEmpty = cells.where((c) => c.isEmpty).length;
      if (countPlayer == 2 && countEmpty == 1) {
        final emptyIndex = pattern.firstWhere((i) => _board[i].isEmpty);
        return emptyIndex;
      }
    }
    return null;
  }

  String _statusText() {
    if (_winner == 'Draw') {
      return 'Draw! Play again?';
    }
    if (_winner != null) {
      return '${_winner!} wins this round';
    }
    if (_isComputerThinking) {
      return 'Computer is thinking...';
    }
    return '$_currentPlayer to move';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 700;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B1020), Color(0xFF10172B), Color(0xFF0C1A2F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final boardSize = min(constraints.maxWidth, constraints.maxHeight) * (isWide ? 0.5 : 0.85);
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: isWide
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildInfoPanel(),
                            const SizedBox(width: 32),
                            _buildBoard(boardSize),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildHeader(),
                            const SizedBox(height: 20),
                            _buildBoard(boardSize),
                            const SizedBox(height: 20),
                            _buildControls(),
                          ],
                        ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInfoPanel() {
    return SizedBox(
      width: 320,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildScoreCard(),
          const SizedBox(height: 24),
          _buildControls(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tic Tac Toe', style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 8),
        Text(
          _statusText(),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white70,
              ),
        ),
      ],
    );
  }

  Widget _buildBoard(double size) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF101C36).withOpacity(0.8),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFF1F2A44), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: GridView.builder(
        itemCount: 9,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemBuilder: (context, index) {
          final value = _board[index];
          final isWinning = _winner != null && _winner != 'Draw' && _isCellWinning(index);
          return GestureDetector(
            onTap: () => _handleTap(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF151F3A),
                    const Color(0xFF1A2948).withOpacity(0.9),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: isWinning ? const Color(0xFF5EEAD4) : const Color(0xFF22304F),
                  width: isWinning ? 2.0 : 1.0,
                ),
              ),
              child: Center(
                child: AnimatedScale(
                  scale: value.isEmpty ? 0.7 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 46,
                      fontWeight: FontWeight.w700,
                      color: value == 'X' ? const Color(0xFF60A5FA) : const Color(0xFFF59E0B),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  bool _isCellWinning(int index) {
    for (final pattern in _winPatterns) {
      if (!pattern.contains(index)) continue;
      final a = _board[pattern[0]];
      final b = _board[pattern[1]];
      final c = _board[pattern[2]];
      if (a.isNotEmpty && a == b && b == c) {
        return true;
      }
    }
    return false;
  }

  Widget _buildScoreCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1B33),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1E2B4A)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _scoreChip('X', _xWins, const Color(0xFF60A5FA)),
          _scoreChip('Draw', _draws, const Color(0xFF94A3B8)),
          _scoreChip('O', _oWins, const Color(0xFFF59E0B)),
        ],
      ),
    );
  }

  Widget _scoreChip(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$value',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0F1B33),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF1E2B4A)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _vsComputer ? 'Play vs Computer' : 'Play vs Friend',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Switch(
                value: _vsComputer,
                onChanged: (value) {
                  setState(() {
                    _vsComputer = value;
                    _resetBoard();
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () => _resetBoard(),
          child: const Text('New Round'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => _resetBoard(keepScore: false),
          child: const Text('Reset Match'),
        ),
      ],
    );
  }
}
