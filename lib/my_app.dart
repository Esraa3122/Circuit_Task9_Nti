import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:e_commerce_elect/src/core/style/store_theme.dart';
import 'package:e_commerce_elect/src/feature/home/data/data_home.dart';
import 'package:e_commerce_elect/src/feature/home/view/screen/home_screen.dart';
import 'package:e_commerce_elect/src/feature/splash/view/screen/splash_screen.dart';
import 'package:e_commerce_elect/src/feature/store/cubit/shop_cubit.dart';

const previewDevices = kDebugMode && bool.fromEnvironment('DEVICE_PREVIEW');

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.catalog});
  final DataHome? catalog;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final controller = ShopCubit();
  late final catalog = widget.catalog ?? DataHome();

  @override
  void dispose() {
    controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider<ShopCubit>.value(
    value: controller,
    child: MaterialApp(
      title: 'Circuit',
      debugShowCheckedModeBanner: false,
      theme: storeTheme(),
      locale: previewDevices ? DevicePreview.locale(context) : null,
      builder: (ctx, child) {
        final scene = ScreenUtilInit(
          designSize: const Size(390, 844),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) => Scene(
            child: Theme(
              data: Theme.of(context).copyWith(
                inputDecorationTheme: Theme.of(context).inputDecorationTheme
                    .copyWith(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.w.clamp(12, 22).toDouble(),
                        vertical: 16.h.clamp(14, 18).toDouble(),
                      ),
                    ),
              ),
              child: child!,
            ),
          ),
          child: child,
        );
        return previewDevices ? DevicePreview.appBuilder(ctx, scene) : scene;
      },
      home: SplashScreen(home: HomeScreen(catalog: catalog)),
    ),
  );
}
