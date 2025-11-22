import 'package:alaafirebase2/viewmodels/auth_vm.dart';
import 'package:flutter/material.dart';

import '../components/custom_button.dart';
import '../components/custom_textfield.dart';
import '../components/google_button.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});
  AuthVM _authVM=AuthVM();
  @override
  Widget build(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              Text("Welcome Back 👋", style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text("Login to continue managing your projects"),
              const SizedBox(height: 40),
              CustomTextField(label: "Email", controller: emailController),
              CustomTextField(label: "Password", controller: passwordController, obscureText: true),
              const SizedBox(height: 20),
              CustomButton(text: "Login", onPressed: ()async {
                final login= await  _authVM.login(Email: emailController.text, Password: passwordController.text);
                if (login != null)
                {
                  Navigator.pushReplacementNamed(context, '/home');
                }
                else
                {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid email or password. Please try again.')),
                  );
                }
              }),
              const SizedBox(height: 10),
              GoogleButton(),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? "),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/register'),
                    child: Text("Register", style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
