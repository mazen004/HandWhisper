import 'package:flutter/material.dart';
import 'package:hand_whisper_app/data/constantes.dart';
import 'package:hand_whisper_app/data/notifier.dart';

class DeviceCard extends StatefulWidget {
  const DeviceCard({super.key});

  @override
  State<DeviceCard> createState() => DeviceCardState();
}

class DeviceCardState extends State<DeviceCard> {
  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10.0,
      children: [
        TextButton(onPressed: () {
          selectedPageNotifier.value = 1;
        },
          style: TextButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30.0),
            ),
          ),
          child: Row(
            spacing: 10.0,
            children: [
              Image(
                width: 75.0,
                height: 75.0,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(25.0),
                    child: child,
                  );
                },
                image: AssetImage('assets/images/logo.png'),
              ),
              Text(
                'Hand Whisper',
                style: KTextStyle.deviceCardTextStyle,
              ),
              Spacer(),
              Icon(Icons.arrow_right_rounded, size: 40.0,),
            ],
          ),
        ),
      ],
    );
  }
}