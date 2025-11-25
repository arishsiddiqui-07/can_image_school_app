import 'dart:io';

import 'package:can_image/core/extensions/custom_extensions.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/sign_up_riverpod.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final GlobalKey<FormState> _signUpKey = GlobalKey<FormState>();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController mobileNoController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          constraints: BoxConstraints(minHeight: screenHeight!),
          padding: const EdgeInsets.all(16.0),
          child: Consumer(
            builder: (context, ref, _) {
              final state = ref.watch(signUpProvider);
              final notifier = ref.read(signUpProvider.notifier);
              return SafeArea(
                child: Form(
                  key: _signUpKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Let's Register\nAccount",
                                style: TextStyle(
                                  fontSize: 24.0,
                                  fontWeight: FontWeight.w600,
                                  color: ColorsConst.black,
                                ),
                              ),
                              const SizedBox(height: 12.0),
                              const Text(
                                'Hello user, you have\na graceful journey.',
                                style: TextStyle(
                                  fontSize: 20.0,
                                  color: ColorsConst.violet,
                                ),
                              ),
                              const SizedBox(height: 8.0),
                              Container(
                                height: 3,
                                width: 50,
                                color: ColorsConst.violet, // underline bar
                              ),
                            ],
                          ),

                          Flexible(
                            child: Image.asset(AssetImages.singIn, width: 80),
                          ),
                        ],
                      ),
                      const SizedBox(height: 45.0),
                      Center(
                        child: GestureDetector(
                          onTap:
                              // state.profilePicPath.isNotEmpty
                              //     ? notifier.gotoImageViewer
                              //     :
                              notifier.pickProfileImage,
                          child: Container(
                            alignment: Alignment.center,
                            height: screenWidth! * 0.3,
                            width: screenWidth! * 0.3,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ColorsConst.indigo.withValues(alpha: 0.1),
                              image: state.profilePicPath.isEmpty
                                  ? null
                                  : DecorationImage(
                                      image: FileImage(
                                        File(state.profilePicPath),
                                      ),
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            child: state.profilePicPath.isEmpty
                                ? const Icon(
                                    Icons.person_outline_rounded,
                                    color: ColorsConst.indigo,
                                    size: 48.0,
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      CustomTextField(
                        controller: firstNameController,
                        label: 'First Name',
                        hint: "Enter First Name Here",
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Please enter first name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16.0),
                      CustomTextField(
                        controller: lastNameController,
                        label: 'Last Name',
                        hint: "Enter last Name Here",
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Please enter last name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16.0),
                      CustomTextField(
                        controller: mobileNoController,
                        label: 'Phone Number',
                        hint: "Enter Phone Number Here",
                        inputFormatter: [
                          LengthLimitingTextInputFormatter(10),
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        keyboardType: TextInputType.phone,
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Please enter Mobile Number';
                          }
                          if (!val.isValidMobileNum()) {
                            return 'Please enter valid Mobile Number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16.0),
                      CustomTextField(
                        controller: passwordController,
                        label: 'Password',
                        isPasswordField: true,
                        hint: "Enter Password Here",
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return 'Please enter Password';
                          }
                          if (!val.isStrongPassword) {
                            return "Enter a strong password (8+ chars, upper & lower case, number, and symbol).";
                          }
                          return null;
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 35.0),
                        child: CustomButton(
                          disable: state.status == ApiStatus.loading,
                          name: 'Sign Up',
                          onTap: () {
                            if (_signUpKey.currentState?.validate() ?? false) {
                              notifier.signUp(
                                firstName: firstNameController.text,
                                lastName: lastNameController.text,
                                mobileNumber: mobileNoController.text,
                                password: passwordController.text,
                              );
                            }
                          },
                        ),
                      ),
                      Center(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              color: ColorsConst.textGrey2,
                            ),
                            children: [
                              const TextSpan(text: 'Already have an account? '),
                              TextSpan(
                                text: 'Log in',
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    Head.offAll(AppPages.login);
                                  },
                                style: const TextStyle(
                                  color: ColorsConst.violet,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
