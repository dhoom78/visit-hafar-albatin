// Flutter entry point: initialize Firebase and run the app.
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final bootstrapResult = await FirebaseBootstrap.initialize();
  runApp(HafarGuideApp(bootstrapResult: bootstrapResult));
}
