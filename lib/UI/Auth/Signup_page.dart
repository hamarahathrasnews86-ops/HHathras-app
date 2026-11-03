import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:hathras/Common/CustomTextFormField.dart';
import 'package:hathras/UI/Auth/Login_Page.dart';
import 'package:hathras/UI/Home.dart';
import 'package:hathras/UI/Main.dart';
import '../../Common/Bold_Text.dart';
import '../../Common/Bold_Text2.dart';
import '../../Common/Rounded_Button.dart';
import '../../Common/Utils.dart';

class Signup_Page extends StatefulWidget {
  const Signup_Page({super.key});

  @override
  State<Signup_Page> createState() => _Signup_PageState();
}

class _Signup_PageState extends State<Signup_Page> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final passwordCont = TextEditingController();
  final confirmPassCont = TextEditingController();
  final emailCont = TextEditingController();
  final nameCont = TextEditingController();
  final phoneCont = TextEditingController();
  final FocusNode passwordFocus = FocusNode();
  final FocusNode confirmPassFocus = FocusNode();
  final FocusNode emailFocus = FocusNode();
  final FocusNode nameFocus = FocusNode();
  final FocusNode phoneFocus = FocusNode();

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
                    BoldText(name: "Sign up with new Account", fontsize: 22),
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
                BoldText2(name: "Get registered with us now!", fontsize: 16),
                SizedBox(height: 25),
                BoldText2(name: "EMAIL ID", fontsize: 16),
                CustomTextFormField(
                  controller: emailCont,
                  focusNode: emailFocus,
                  onFieldSubmitted: (value) {
                    Utils.fieldFocusChange(context, emailFocus, nameFocus);
                  },
                  validationType: ValidationType.email,
                  hintText: "Enter email-id",
                ),
                SizedBox(height: 12),
                BoldText2(name: "USERNAME", fontsize: 16),
                CustomTextFormField(
                  controller: nameCont,
                  focusNode: nameFocus,
                  validationType: ValidationType.username,
                  hintText: "Enter full name",
                  onFieldSubmitted: (value) {
                    Utils.fieldFocusChange(context, nameFocus, phoneFocus);
                  },
                ),
                SizedBox(height: 12),
                BoldText2(name: "PHONE NUMBER", fontsize: 16),
                CustomTextFormField(
                  controller: phoneCont,
                  focusNode: phoneFocus,
                  validationType: ValidationType.phone,
                  hintText: "Enter phone number",
                  onFieldSubmitted: (value) {
                    Utils.fieldFocusChange(context, phoneFocus, passwordFocus);
                  },
                ),
                SizedBox(height: 12),
                BoldText2(name: "PASSWORD", fontsize: 16),
                CustomTextFormField(
                  controller: passwordCont,
                  focusNode: passwordFocus,
                  validationType: ValidationType.amount,
                  onFieldSubmitted: (value) {
                    Utils.fieldFocusChange(context, passwordFocus, confirmPassFocus);
                  },
                  hintText: "Enter password",
                ),
                SizedBox(height: 12),
                BoldText2(name: "CONFIRM PASSWORD", fontsize: 16),
                CustomTextFormField(
                  controller: confirmPassCont,
                  focusNode: confirmPassFocus,
                  validationType: ValidationType.amount,
                  hintText: "Confirm password",
                ),
                SizedBox(height: 12),
                Container(height: 50,width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.red
                  ),
                  child: TextButton(child: Text("SUBMIT",style: TextStyle(color: Colors.white),),
                    onPressed: (){
                     // if (_formKey.currentState?.validate() ?? false) {
                        Get.to(()=>Main());
                      // }else{
                      //   ScaffoldMessenger.of(context).showSnackBar(
                      //     SnackBar(content: Text('Please Enter Your Data')),
                      //   );
                      // }
                      },
                  ),
                ),
                SizedBox(height: 12),
                Row(mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    BoldText2(name: "Do you have an Account ?", fontsize: 16),
                    TextButton(onPressed: (){
                      Get.to(()=>Login_Page());
                    }, child: Text("Login",style: TextStyle(color: Colors.blue),))
                  ],
                ),
                SizedBox(height: 10),
                Align(
                  alignment: Alignment.center,
                  child: InkWell(
                    onTap: () {
                    },
                    child: BoldText2(name: 'Or Sign up with', fontsize: 16),
                  ),
                ),
                SizedBox(height: 12),
                Row(mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset("Assets/Images/img.png",height: h*0.028,),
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

  @override
  void dispose() {
    passwordCont.dispose();
    confirmPassCont.dispose();
    emailCont.dispose();
    nameCont.dispose();
    phoneCont.dispose();
    passwordFocus.dispose();
    confirmPassFocus.dispose();
    emailFocus.dispose();
    nameFocus.dispose();
    phoneFocus.dispose();
    super.dispose();
  }
}
