import 'package:flutter/material.dart';

import 'PhoneNumberScreen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding:  EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

               SizedBox(height: 60),
              Image.asset("assets/welcome.png"),
               SizedBox(height: 40),
               Text(
                "Let's Get Started",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                  color: Colors.teal,
                ),
              ),
              SizedBox(height: 14),
              Text(
                "Manage your Address Book easily\nand stay connected.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),

               SizedBox(height: 50),

              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      icon:  Icon(Icons.login, size: 24, color: Colors.white),
                      label:  Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => PhoneNumberScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        elevation: 5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        shadowColor: Colors.tealAccent,
                      ),
                    ),
                  ),

                  SizedBox(height: 20),

                ],
              ),

              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}