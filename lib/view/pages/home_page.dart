import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        spacing: 10.0,
        children: [
          Lottie.asset('assets/lotties/hand_shake.json'),
          Text(
            'Welcome to Hand Whisper App!',
            style: TextStyle(
              fontSize: 20.0,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          Text(
            'We Break Communication Barriers...',
              style: TextStyle(
                fontSize: 16.0,
                color: Theme.of(context).colorScheme.primary,
              ),
            )
        ]
      ),
    );
  }
}
