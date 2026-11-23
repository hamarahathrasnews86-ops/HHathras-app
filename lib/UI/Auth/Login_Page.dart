import 'package:flutter/material.dart';
import 'package:hathras/UI/Auth/Signup_page.dart';
// import 'package:hathras/UI/Auth/Signup_page.dart';
import 'package:hathras/UI/Main.dart';

import '../../Common/Bold_Text.dart';
import '../../Common/Bold_Text2.dart';
import 'package:get/get.dart';

import '../../Common/CustomTextFormField.dart';
import '../../Common/Utils.dart';

class Login_Page extends StatefulWidget {
  const Login_Page({super.key});

  @override
  State<Login_Page> createState() => _Login_PageState();
}

class _Login_PageState extends State<Login_Page> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final passwordCont = TextEditingController();
  final emailCont = TextEditingController();
  final FocusNode passwordFocus = FocusNode();
  final FocusNode emailFocus = FocusNode();

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Image.asset(
              'Assets/Images/app.png',
              height: h * 0.05,
              fit: BoxFit.cover,
            ),
            Spacer(), // This pushes everything to the left
          ],
        ),
        titleSpacing: -40.0,
        leading: Container(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: h * 0.02),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    BoldText(name: "Login Account", fontsize: 22),
                    CircleAvatar(
                      child: ClipOval(
                        child: Image.asset(
                          "Assets/Images/img_1.png",
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ],
                ),
                BoldText2(
                    name: "Hello,Welcome back to your Account", fontsize: 16),
                SizedBox(height: 25),
                BoldText2(name: "EMAIL ID", fontsize: 16),
                CustomTextFormField(
                  controller: emailCont,
                  focusNode: emailFocus,
                  onFieldSubmitted: (value) {
                    Utils.fieldFocusChange(context, emailFocus, passwordFocus);
                  },
                  validationType: ValidationType.email,
                  hintText: "Enter email-id",
                ),
                SizedBox(height: 12),
                BoldText2(name: "PASSWORD", fontsize: 16),
                CustomTextFormField(
                  controller: passwordCont,
                  focusNode: passwordFocus,
                  validationType: ValidationType.amount,
                ),
                SizedBox(height: 12),
                SizedBox(height: 12),
                Container(
                  height: 50,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.red),
                  child: TextButton(
                    child: Text(
                      "SUBMIT",
                      style: TextStyle(color: Colors.white),
                    ),
                    onPressed: () {
                      // if (_formKey.currentState?.validate() ?? false) {
                      Get.to(() => const Main());
                      // }else{
                      //   ScaffoldMessenger.of(context).showSnackBar(
                      //     SnackBar(content: Text('Please Enter Your Data')),
                      //   );
                      // }
                    },
                  ),
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    BoldText2(name: "Not register yet ?", fontsize: 16),
                    TextButton(
                        onPressed: () {
                          Get.to(() => Signup_Page());
                        },
                        child: Text(
                          "Create Account",
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ))
                  ],
                ),
                SizedBox(height: 10),
                Align(
                  alignment: Alignment.center,
                  child: InkWell(
                    onTap: () {},
                    child: BoldText2(name: 'Or Sign up with', fontsize: 16),
                  ),
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      "Assets/Images/img.png",
                      height: h * 0.028,
                    ),
                    SizedBox(
                      width: 20,
                    ),
                    BoldText(name: "Google", fontsize: 22),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
