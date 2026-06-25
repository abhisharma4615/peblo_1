import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

class ConfettiOverlay extends StatelessWidget {
  final ConfettiController controller;

  const ConfettiOverlay({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: ConfettiWidget(
        confettiController: controller,
        blastDirectionality: BlastDirectionality.explosive,
        shouldLoop: false,
        numberOfParticles: 25,   
        colors: const [
          Color(0xffFFC107), 
          Color(0xffE91E63), 
          Color(0xff2196F3), 
          Color(0xff4CAF50), 
          Color(0xff9C27B0), 
          Color(0xffFF5722), 
        ],
      ),
    );
  }
}
