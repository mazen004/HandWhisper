import 'package:flutter/widgets.dart';
import 'package:flutter_bluetooth_serial_plus/flutter_bluetooth_serial_plus.dart';

ValueNotifier<int> selectedPageNotifier = ValueNotifier(0);
ValueNotifier<bool> isDarkModeNotifier = ValueNotifier(true);
ValueNotifier<bool> isConnectedNotifier = ValueNotifier(false);
ValueNotifier<BluetoothDevice?> selectedDeviceNotifier = ValueNotifier(null);
