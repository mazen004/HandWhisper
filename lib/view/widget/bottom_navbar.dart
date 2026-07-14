import 'package:flutter/material.dart';
import 'package:hand_whisper_app/data/notifier.dart';

class BottemNavigation extends StatefulWidget {
  const BottemNavigation({super.key});

  @override
  State<BottemNavigation> createState() => BottemNavigationState();
}

class BottemNavigationState extends State<BottemNavigation> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: selectedPageNotifier, 
      builder: (context, selectedPage, child) {
        return NavigationBar(
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.bluetooth_connected_outlined),
              selectedIcon: Icon(Icons.bluetooth_connected_outlined),
              label: 'My Device',
            ),
            NavigationDestination(
              icon: Icon(Icons.link_outlined),
              selectedIcon: Icon(Icons.link_outlined),
              label: 'Connect Device',
            ),
          ],
          onDestinationSelected: (int index) {
            setState(() {
              selectedPageNotifier.value = index;
            });
          },
          selectedIndex: selectedPage,
        );
      },
    );
  }
}