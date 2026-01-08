import 'package:chat_app/components/my_button.dart';
import 'package:chat_app/components/my_text_field.dart';
import 'package:chat_app/services/auth/auth_services.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatelessWidget {
  final void Function()? onTap;
  LoginPage({super.key, required this.onTap});

  final emailController = TextEditingController();

  final passwordController = TextEditingController();

  void signIn(BuildContext context) async {
    // get auth service
    final authServices = AuthServices();
    try {
      await authServices.signInWithEmailAndPassword(
        emailController.text,
        passwordController.text,
      );
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Login",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 25),
              // logo
              Icon(
                Icons.message,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),

              SizedBox(height: 25),

              // welcome back! you have been missed
              Text(
                "Welcome back You've been missed!",
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
              SizedBox(height: 25),

              // email text field
              MyTextField(
                controller: emailController,
                hintText: "Email..",
                obscureText: false,
              ),
              // password text field
              MyTextField(
                controller: passwordController,
                hintText: "Password",
                obscureText: true,
              ),
              SizedBox(height: 25),

              // login button
              MyButton(
                onTap: () => signIn(context),
                child: Text(
                  "Login",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              SizedBox(height: 25),

              // not a member register
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Not a member",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    SizedBox(width: 5),
                    GestureDetector(
                      onTap: onTap,
                      child: Text(
                        "Register Now",
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
