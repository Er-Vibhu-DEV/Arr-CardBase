import 'package:flutter/material.dart';

Map<String, ValueNotifier<int>> brightnessNotifiers = {};

bool internalUpdate = false;

final ValueNotifier<bool> deviceRefreshNotifier = ValueNotifier(false);

final ValueNotifier<String> usernameNotifier = ValueNotifier<String>('');
