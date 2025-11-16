import 'package:Address/screens/AddressListScreen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'VerifyOtpScreen.dart';
import 'WelcomeScreen.dart';

class AuthController extends GetxController {
  var phoneController = TextEditingController();
  var verificationId = "".obs;
  var isLoading = false.obs;

  Future<void> verifyPhone() async {
    isLoading.value = true;

    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: "+91${phoneController.text}",
      verificationCompleted: (PhoneAuthCredential credential) async {
        await FirebaseAuth.instance.signInWithCredential(credential);
        isLoading.value = false;
        Get.off(() => AddressListScreen());
      },
      verificationFailed: (FirebaseAuthException e) {
        isLoading.value = false;
        Get.snackbar("Error", e.message.toString());
      },
      codeSent: (String id, int? token) {
        verificationId.value = id;
        isLoading.value = false;
        Get.to(() => VerifyOtpScreen(
          phoneNumber: phoneController.text,
          verificationId: verificationId.value,
        ));
      },
      codeAutoRetrievalTimeout: (String id) {
        verificationId.value = id;
        isLoading.value = false;
      },
    );
  }
}

class PhoneNumberScreen extends StatefulWidget {
  @override
  _PhoneNumberScreenState createState() => _PhoneNumberScreenState();
}

class _PhoneNumberScreenState extends State<PhoneNumberScreen> {
  final AuthController auth = Get.put(AuthController());
  final TextEditingController phoneInput = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.22,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/Bgimage.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.18),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20),
                      Text(
                        'Enter your\nPhone number',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'We\'ll send you a verification code',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      SizedBox(height: 60),

                      Container(
                        padding: EdgeInsets.only(left: 20, top: 8, bottom: 8, right: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.teal.shade100),
                        ),
                        child: Form(
                          key: formKey,
                          child: Row(
                            children: [
                              Row(
                                children: [
                                  Text('🇮🇳', style: TextStyle(fontSize: 20)),
                                  SizedBox(width: 8),
                                  Text('+91', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                                  SizedBox(width: 8),
                                ],
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  controller: phoneInput,
                                  cursorColor: Colors.teal,
                                  keyboardType: TextInputType.phone,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Enter your number',
                                    border: InputBorder.none,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter phone number';
                                    }
                                    if (value.length != 10) {
                                      return 'Enter valid 10-digit number';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 40),

                      Obx(() {
                        return SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () {
                              if (!formKey.currentState!.validate()) return;

                              auth.phoneController.text = phoneInput.text;
                              auth.verifyPhone();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: auth.isLoading.value
                                ? SpinKitThreeBounce(color: Colors.white, size: 22)
                                : Text(
                              'Continue',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.off(() => WelcomeScreen());
        },
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 5,
        mini: true, // This makes it smaller
        child: Icon(Icons.arrow_back_ios_new, size: 16),
      ),
    );
  }
}
