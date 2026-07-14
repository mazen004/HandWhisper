import 'package:flutter/material.dart';
import 'package:hand_whisper_app/data/notifier.dart';
import 'package:hand_whisper_app/view/pages/connect_device_page.dart';
import 'package:hand_whisper_app/view/pages/settings_page.dart';
import 'package:hand_whisper_app/view/pages/view_device_page.dart';
import 'pages/home_page.dart';
import 'widget/bottom_navbar.dart';

List<Widget> pages = [
  HomePage(),
  ViewDevice(),
  ConnectDevice()
];

class WidgetTree extends StatefulWidget {
  const WidgetTree({super.key});

  @override
  State<WidgetTree> createState() => WidgetTreeState();
}

class WidgetTreeState extends State<WidgetTree> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Hand Whisper App'),
        actions: [
          IconButton(
            onPressed: () {
              isDarkModeNotifier.value = !isDarkModeNotifier.value;
            },
            icon: ValueListenableBuilder<bool>(
              valueListenable: isDarkModeNotifier,
              builder: (context, bool isDarkmode, child) {
                return Icon( isDarkmode ? Icons.light_mode_outlined : Icons.dark_mode_outlined );
              },
            ), 
          ),
          IconButton(onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) {
              return SettingsPage();
            },));
          }, icon: Icon(Icons.settings_outlined))
        ],
      ),
      
      body: ValueListenableBuilder<int>(
        valueListenable: selectedPageNotifier, 
        builder: (context, selectedPage, child) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.0),
            child: pages[selectedPage],
          );
        },
      ),
      
      bottomNavigationBar: BottemNavigation(),
    );
  }
}