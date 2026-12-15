import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cospace_vendor/app.dart';
import 'package:cospace_vendor/core/services/notification_service.dart';
import 'package:cospace_vendor/core/storage/cache_helper.dart';
import 'package:cospace_vendor/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    developer.log('Firebase initialization note: $e');
  }

  await CacheHelper.init();

  try {
    await NotificationService.instance.init();
  } catch (e) {
    developer.log('NotificationService initialization note: $e');
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const CoSpaceVendorApp());
}
