import 'package:Address/screens/AddressListScreen.dart';
import 'package:Address/screens/VerifyOtpScreen.dart';
import 'package:Address/screens/WelcomeScreen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'screens/PhoneNumberScreen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      color: Colors.teal,
      title: "Address App",
      home: WelcomeScreen()
    );
  }
}
