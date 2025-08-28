import 'package:flutter/material.dart';
import 'juego_screen.dart';
import 'loteria_screen.dart';

class HomeScreen extends StatelessWidget {
  final List<Map<String, dynamic>> juegos = [
    {
      "titulo": "Bingo Bola 75",
      "imagen": "assets/images/bingo75.png",
      "builder": (context) => JuegoScreen(tipoJuego: "Bola 75"),
    },
    {
      "titulo": "Bingo Bola 90",
      "imagen": "assets/images/bingo90.png",
      "builder": (context) => JuegoScreen(tipoJuego: "Bola 90"),
    },
    {
      "titulo": "Lotería",
      "imagen": "assets/images/loteria.png",
      "builder": (context) => LoteriaScreen(tipo: "Lotería"),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selecciona tu Juego'),
        centerTitle: true,
        backgroundColor: const Color(0xFF5A2D82), // púrpura
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF5A2D82), Color(0xFF3AB0FF)], // púrpura → azul
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          itemCount: juegos.length,
          itemBuilder: (context, index) {
            final juego = juegos[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => juego["builder"](context),
                  ),
                );
              },
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.95, end: 1.0),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                builder: (context, scale, child) {
                  return Transform.scale(scale: scale, child: child);
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    gradient: const LinearGradient(
                      colors: [Colors.orangeAccent, Colors.deepOrange],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 12,
                        spreadRadius: 2,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Hero(
                            tag: juego["titulo"],
                            child: Image.asset(
                              juego["imagen"],
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Center(
                          child: Text(
                            juego["titulo"],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              shadows: [
                                Shadow(
                                  color: Colors.black45,
                                  blurRadius: 6,
                                  offset: Offset(2, 3),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
