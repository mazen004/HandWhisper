import 'package:flutter/material.dart';
import 'package:hand_whisper_app/data/constantes.dart';
import 'package:hand_whisper_app/data/notifier.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => SettingsPageState();
}

class SettingsPageState extends State<SettingsPage> {
  bool dropDownValue = isDarkModeNotifier.value;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar : AppBar(
        title: Text('Settings'),
      ),
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.0),
        child: SingleChildScrollView(
          child: Column(
            spacing: 10.0,
            children: [
              Row(
                children: [
                  Text(
                    'Display mode: ',
                    style: KTextStyle.settingTextStyle,
                  ),
                  Spacer(),
                  Text(
                    isDarkModeNotifier.value ? 'Dark Mode' : 'Light Mode',
                    style: KTextStyle.settingTextStyle,
                    ),
                  ValueListenableBuilder(
                    valueListenable: isDarkModeNotifier,
                    builder: (context, isDarkMode, child) {
                      return Checkbox.adaptive(
                        value: isDarkModeNotifier.value,
                        onChanged: (bool? value) {
                          if (value != null){
                            isDarkModeNotifier.value = value;
                          }
                        },
                      );
                    }
                  )
                ],
              ),
              Divider(),
              Row(
                children: [
                  Text(
                    'Version:',
                    style: KTextStyle.settingTextStyle,
                    ),
                  Spacer(),
                  Text(
                    '1.0.0v',
                    style: KTextStyle.settingTextStyle,
                    ),
                ],
              ),
            ],
          )
        ),
      ),
    );
  }
}