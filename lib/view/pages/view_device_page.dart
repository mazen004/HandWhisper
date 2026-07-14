import 'dart:typed_data';
import '../../data/notifier.dart'; 
import 'package:flutter/material.dart';
import 'package:translator/translator.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_bluetooth_serial_plus/flutter_bluetooth_serial_plus.dart';


class ViewDevice extends StatefulWidget {
  const ViewDevice({super.key});

  @override
  State<ViewDevice> createState() => ViewDeviceState();
}

class ViewDeviceState extends State<ViewDevice> {
  TextEditingController controllerSend = TextEditingController(); 
  String sentWord = 'No Data Sent Yet';
  String receivedData = 'No Word Received Yet.';
  String translatedReceivedData = ''; 
  
  String languageValue = 'en'; 

  BluetoothConnection? connection;
  FlutterTts flutterTts = FlutterTts();
  final translator = GoogleTranslator();

  bool isConnecting = false;

  final List<Map<String, String>> languagesItems = [
    {'value': 'en', 'name': 'English', 'flag': 'US'},
    {'value': 'ar', 'name': 'Arabic', 'flag': 'SA'},
    {'value': 'es', 'name': 'Spanish', 'flag': 'ES'},
    {'value': 'fr', 'name': 'French', 'flag': 'FR'},
    {'value': 'de', 'name': 'German', 'flag': 'DE'},
  ];

  late final List<DropdownMenuItem<String>> languageDropdownMenuItems = dropdownItems();

  List<DropdownMenuItem<String>> dropdownItems() {
    return languagesItems.map((lang) {
      return DropdownMenuItem<String>(
        value: lang['value'],
        child: Row(
          children: [
            // CountryFlagsPro.getFlag(
            //   lang['flag']!,
            //   height: 20,
            //   width: 30,
            //   borderRadius: BorderRadius.circular(3),
            // ),
            Text(lang['name']!),
          ],
        ),
      );
    }).toList();
  }

  @override
  void initState() {
    super.initState();
  }

  Future<void> _handleTranslation(String text, String targetLang) async {
    if (text.isEmpty || !mounted) return;

    String translated = await translator.translate(text, to: targetLang).then((t) => t.text);

    if (mounted) {
      setState(() {
        translatedReceivedData = translated;
      });
    }
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    if (connection != null || isConnecting || !mounted) return;

    setState(() => isConnecting = true);
    isConnectedNotifier.value = false;

    try {
      connection = await BluetoothConnection.toAddress(device.address);

      if (mounted) {
        isConnectedNotifier.value = true;
      }
      
      connection!.input!.listen((data) {
        String text = String.fromCharCodes(data).trim();
        if (mounted) { 
          setState(() {
            receivedData = text;
          });
          
          _handleTranslation(text, languageValue);
        }
      }).onDone(() {
        if (mounted) { 
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Bluetooth device disconnected.'),
              backgroundColor: Colors.orange,
            ),
          );
          isConnectedNotifier.value = false;
          connection = null;
        }
      });

      if (mounted) { 
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connected to ${device.name ?? "device"}!'),
            backgroundColor: Colors.green,
          ),
        );
      }

    } catch (e) {
      connection = null;
      print("Bluetooth connection error: $e");

      if (mounted) { 
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connection failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) { 
        setState(() => isConnecting = false);
      }
    }
  }
  
  void disconnectDevice() async {
    if (connection != null && connection!.isConnected) {
      try {
        await connection!.close();
        connection = null;
        if (mounted) {
          isConnectedNotifier.value = false;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Successfully disconnected from device.'),
              backgroundColor: Colors.blue,
            ),
          );
        }
      } catch (e) {
        print("Error during disconnection: $e");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error disconnecting: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void sendText() {
    if (connection != null && connection!.isConnected) {
      String textToSend = controllerSend.text.trim();
      if (textToSend.isNotEmpty) {
        textToSend = '$textToSend\n'; 

        connection!.output.add(Uint8List.fromList(textToSend.codeUnits));
        
        connection!.output.allSent.then((_) {
          if (mounted) { 
            setState(() {
              sentWord = controllerSend.text.trim(); 
            });
            controllerSend.clear();
          }
        });

      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Not connected to a device.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> speakTranslated(String text, {String targetLang = 'en'}) async {
    if (text.isEmpty || !mounted) return;

    await flutterTts.speak("Translating..."); 
    
    await flutterTts.setLanguage(targetLang);
    await flutterTts.setPitch(1.0);
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.speak(translatedReceivedData);
  }

  void stopVoice() async {
    await flutterTts.stop();
  }

  @override
  void dispose() {
    connection?.close();
    connection?.dispose();
    
    flutterTts.stop();
    controllerSend.dispose(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    BluetoothDevice? selectedDevice = selectedDeviceNotifier.value;

    return SingleChildScrollView(
      child: Column(
        spacing: 10.0,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
         Row(
            children: [
              Text('Select Language: '),
              Spacer(),
              DropdownButton<String>(
                value: languageValue,
                underline: Container(),
                items: languageDropdownMenuItems,
                onChanged: (String? value) async {
                  setState(() {
                    languageValue = value!;
                  });
                  
                  if (receivedData != 'No Word Received' && receivedData.isNotEmpty) {
                    await _handleTranslation(receivedData, languageValue);
                  } else {
                    setState(() {
                      translatedReceivedData = 'Language changed. No Word Received.';
                    });
                  }
                },
              ),
            ],
          ),


          // Row containing Image and Title
          Row(
            children: [
              Image(
                width: 90.0,
                height: 90.0,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(25.0),
                    child: child,
                  );
                },
                image: AssetImage('assets/images/device_logo.png'),
              ),
              Text(
                '\tHand Whisper Device',
                style: TextStyle(
                  fontSize: 24.0,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),


          // --- Connection Status Display ---
          ValueListenableBuilder<bool>(
            valueListenable: isConnectedNotifier,
            builder: (context, connectedState, _) {
              return Text(
                'Connection Status: ${connectedState ? 'Connected' : 'Disconnected'}',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                  color: connectedState ? Colors.green : Colors.red,
                ),
              );
            },
          ),


          // --- Connect/Disconnect Buttons ---
          if (selectedDevice != null) 
            ValueListenableBuilder<bool>(
              valueListenable: isConnectedNotifier,
              builder: (context, connectedState, _) {
                
                // Display Disconnect button if connected
                if (connectedState) {
                  return TextButton(
                    onPressed: disconnectDevice,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red,
                      alignment: Alignment.centerLeft, 
                      padding: EdgeInsets.zero,
                    ),
                    child: Text(
                      'Disconnect from ${selectedDevice.name ?? 'Device'}',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                }
                
                return ElevatedButton(
                  onPressed: isConnecting
                      ? null
                      : () => connectToDevice(selectedDevice),
                  child: isConnecting
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text('Connect to ${selectedDevice.name ?? "Device"}'),
                );
              },
            ),
          
          if (selectedDevice == null)
            Text(
              'No device selected. Please go back and select a device.',
              style: TextStyle(color: Colors.orange),
            ),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ValueListenableBuilder<bool>( 
                  valueListenable: isConnectedNotifier,
                  builder: (context, isConnected, child) {
                    return TextField(
                      controller: controllerSend,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        border: InputBorder.none, 
                        hintText: 'Type Your Input Here',
                      ),
                      enabled: isConnected,
                    );
                  }
                ),
              ),
              IconButton(
                onPressed: isConnectedNotifier.value ? sendText : null, 
                icon: Icon(Icons.send_outlined),
              ),
            ],
          ),

          Text('Sent Word: $sentWord'),

          Divider(),
          
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Received Word: '),
              Expanded(
                child: Text(receivedData)
              ),
            ],
          ),
          
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Translated : ',
              ),
              Expanded(child: Text(translatedReceivedData)),
            ],
          ),

          Divider(),
          
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Voice Play:\t'),
              Expanded(child: Text(translatedReceivedData != '' && receivedData != 'No Word Received Yet.' ? translatedReceivedData : '')),
              Spacer(),
              Row(
                children: [
                  IconButton(
                    onPressed: translatedReceivedData.isNotEmpty 
                      ? () => speakTranslated(receivedData, targetLang: languageValue) 
                      : null,
                    icon: Icon(Icons.play_arrow_outlined),
                    color: translatedReceivedData.isNotEmpty ? Colors.teal: Colors.grey,
                  ),
                  IconButton(
                    onPressed: stopVoice,
                    icon: Icon(Icons.stop_outlined),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}