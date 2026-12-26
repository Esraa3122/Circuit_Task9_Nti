import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';

import 'package:e_commerce_elect/my_app.dart';
import 'package:e_commerce_elect/src/core/helper/cash_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Cash.init();
  runApp(
    previewDevices
        ? DevicePreview(builder: (_) => const MyApp())
        : const MyApp(),
  );
}
