import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class JuegoScreen extends StatefulWidget {
  final String tipoJuego;

  const JuegoScreen({super.key, required this.tipoJuego});

  @override
  State<JuegoScreen> createState() => _JuegoScreenState();
}

class _JuegoScreenState extends State<JuegoScreen>
    with SingleTickerProviderStateMixin {
  int? currentBall;
  List<int> drawnBalls = []; // todos los números sorteados
  Timer? _timer;
  bool isPlaying = false;
  late int maxNumber;

  int _sorteoInterval = 8;
  final ScrollController _scrollController = ScrollController();
  final FlutterTts _flutterTts = FlutterTts();

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    if (widget.tipoJuego == "Bola 75") {
      maxNumber = 75;
    } else if (widget.tipoJuego == "Bola 90") {
      maxNumber = 90;
    } else {
      maxNumber = 54; // Lotería
    }

    _flutterTts.setLanguage("es-MX");
    _flutterTts.setSpeechRate(0.5);
    _flutterTts.setVolume(1.0);
    _flutterTts.setPitch(1.0);

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
      lowerBound: 0.8,
      upperBound: 1.2,
    );
  }

  Future<void> _speakNumber(int number) async {
    await _flutterTts.speak(number.toString());
  }

  void _drawBall() {
    if (drawnBalls.length >= maxNumber) return;
    final rand = Random();
    int newBall;
    do {
      newBall = rand.nextInt(maxNumber) + 1;
    } while (drawnBalls.contains(newBall));

    setState(() {
      currentBall = newBall;
      drawnBalls.add(newBall);
      _speakNumber(newBall);
      _animationController.forward(from: 0.8);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    });
  }

  void _startGame() {
    _timer?.cancel();
    _timer = Timer.periodic(
      Duration(seconds: _sorteoInterval),
      (_) => _drawBall(),
    );
    setState(() => isPlaying = true);
  }

  void _togglePlayPause() {
    if (isPlaying) {
      _timer?.cancel();
      setState(() => isPlaying = false);
    } else {
      _startGame();
    }
  }

  Future<void> _resetGame() async {
    bool wasPlaying = isPlaying;
    if (isPlaying) _timer?.cancel();
    setState(() => isPlaying = false);

    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C1A47),
        title: const Text(
          "Confirmación",
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          "¿Seguro que quieres reiniciar el juego?",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              "Cancelar",
              style: TextStyle(color: Colors.orangeAccent),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              "Reiniciar",
              style: TextStyle(color: Colors.orangeAccent),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _timer?.cancel();
      setState(() {
        drawnBalls.clear();
        currentBall = null;
      });
    } else if (wasPlaying) {
      _startGame();
    }
  }

  void _changeInterval() {
    showDialog(
      context: context,
      builder: (context) {
        int tempInterval = _sorteoInterval;
        return AlertDialog(
          backgroundColor: const Color(0xFF2C1A47),
          title: const Text(
            "Tiempo de sorteo",
            style: TextStyle(color: Colors.white),
          ),
          content: StatefulBuilder(
            builder: (context, setStateDialog) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Slider(
                    value: tempInterval.toDouble(),
                    min: 3,
                    max: 15,
                    divisions: 12,
                    activeColor: Colors.orangeAccent,
                    label: "$tempInterval seg",
                    onChanged: (value) {
                      setStateDialog(() {
                        tempInterval = value.toInt();
                      });
                    },
                  ),
                  Text(
                    "Tiempo seleccionado: $tempInterval segundos",
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Cancelar",
                style: TextStyle(color: Colors.orangeAccent),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
              ),
              onPressed: () {
                setState(() {
                  _sorteoInterval = tempInterval;
                  if (isPlaying) _startGame();
                });
                Navigator.pop(context);
              },
              child: const Text(
                "Aceptar",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    _flutterTts.stop();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final letters =
        (widget.tipoJuego == "Bola 75" || widget.tipoJuego == "Bola 90")
        ? ["B", "I", "N", "G", "O"]
        : ["F", "I", "C", "H", "A"];

    List<Widget> bingoRows = [];
    if (widget.tipoJuego == "Bola 75" || widget.tipoJuego == "Bola 90") {
      int totalRows = (maxNumber / 5).ceil();
      for (int i = 0; i < totalRows; i++) {
        List<Widget> rowBalls = [];
        for (int j = 1; j <= 5; j++) {
          int number = i * 5 + j;
          if (number > maxNumber) break;
          bool isDrawn = drawnBalls.contains(number);

          rowBalls.add(
            Container(
              width: 50,
              height: 50,
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isDrawn
                    ? const LinearGradient(
                        colors: [Colors.orangeAccent, Colors.deepOrange],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Colors.white, Colors.white70],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                border: Border.all(
                  color: isDrawn ? Colors.purpleAccent : Colors.black26,
                ),
                boxShadow: isDrawn
                    ? [
                        BoxShadow(
                          color: Colors.yellow.withOpacity(0.5),
                          blurRadius: 6,
                          spreadRadius: 2,
                        ),
                      ]
                    : [],
              ),
              alignment: Alignment.center,
              child: Text(
                number.toString(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDrawn ? Colors.white : Colors.black,
                ),
              ),
            ),
          );
        }
        bingoRows.add(
          Row(mainAxisAlignment: MainAxisAlignment.center, children: rowBalls),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tipoJuego),
        backgroundColor: const Color(0xFF5A2D82), // púrpura
        actions: [
          PopupMenuButton<String>(
            color: const Color(0xFF2C1A47),
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'timer') _changeInterval();
              if (value == 'play') _togglePlayPause();
              if (value == 'reset') _resetGame();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'timer',
                child: Row(
                  children: const [
                    Icon(Icons.access_time, color: Colors.orangeAccent),
                    SizedBox(width: 8),
                    Text("Tiempo", style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'play',
                child: Row(
                  children: [
                    Icon(
                      isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.orangeAccent,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isPlaying ? "Pausar" : "Iniciar",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'reset',
                child: Row(
                  children: const [
                    Icon(Icons.refresh, color: Colors.orangeAccent),
                    SizedBox(width: 8),
                    Text("Reiniciar", style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF5A2D82), Color(0xFF3AB0FF)], // púrpura → azul
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              Center(
                child: Column(
                  children: [
                    ScaleTransition(
                      scale: _animationController,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Colors.lightBlueAccent, Colors.blue],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.purple.withOpacity(0.6),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          currentBall?.toString() ?? "",
                          style: const TextStyle(
                            fontSize: 40,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Fichas: ${drawnBalls.length} / $maxNumber',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                height: 80,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    double circleWidth = 50;
                    double spacing = 10;
                    double initialPadding = 5;
                    return SingleChildScrollView(
                      controller: _scrollController,
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          SizedBox(width: initialPadding),
                          ...drawnBalls.reversed.map((ball) {
                            bool isLatest = ball == currentBall;
                            return Container(
                              width: circleWidth,
                              height: circleWidth,
                              margin: EdgeInsets.only(right: spacing),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: isLatest
                                    ? const LinearGradient(
                                        colors: [Colors.yellow, Colors.orange],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      )
                                    : const LinearGradient(
                                        colors: [
                                          Colors.deepPurple,
                                          Colors.blue,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                border: Border.all(
                                  color: isLatest
                                      ? Colors.white
                                      : Colors.orangeAccent,
                                ),
                                boxShadow: isLatest
                                    ? [
                                        BoxShadow(
                                          color: Colors.yellow.withOpacity(0.5),
                                          blurRadius: 10,
                                          spreadRadius: 2,
                                        ),
                                      ]
                                    : [],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                ball.toString(),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isLatest ? Colors.black : Colors.white,
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: letters.map((letter) {
                  return Container(
                    width: 50,
                    height: 50,
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Colors.deepPurple, Colors.blueAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      letter,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              ...bingoRows,
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
