import 'package:exam_preparation_checklist/auth/login_page.dart';
import 'package:exam_preparation_checklist/input_field.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _cPasswordController = TextEditingController();

  final SupabaseClient _supabase = Supabase.instance.client;
  bool _isLoading = false;

  Future<void> register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      _isLoading = true;
    });

    try {
      print("try");
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
      );
      print("Auth: ${authResponse.user}");
      final user = authResponse.user;

      if (user != null) {
        print("User: $user");
        await _supabase.from('profiles').insert({
          'id': user.id,
          'username': name,
          'email': email,
        });
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Registered Successfully!!")));
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    } on AuthApiException catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }

    _nameController.clear();
    _emailController.clear();
    _passwordController.clear();
    _cPasswordController.clear();

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Register"),
        backgroundColor: const Color.fromARGB(255, 19, 103, 129),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: SizedBox(
            width: 300,
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Create Account",
                    style: GoogleFonts.concertOne(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 19, 103, 129),
                    ),
                  ),
                  const SizedBox(height: 25),
                  InputField(
                    controller: _nameController,
                    keyBoardType: TextInputType.text,
                    label: "Name",
                    hint: "Enter Name",
                    icon: Icons.person,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Field is empty!!";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  InputField(
                    controller: _emailController,
                    keyBoardType: TextInputType.emailAddress,
                    label: "Email",
                    hint: "Enter Email",
                    icon: Icons.email,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Field is empty!!";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  InputField(
                    controller: _passwordController,
                    keyBoardType: TextInputType.visiblePassword,
                    label: "Password",
                    hint: "Enter Password",
                    icon: Icons.lock,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Field is empty!!";
                      }
                      if (value.length < 8) {
                        return "Minimum 8 characters required";
                      }
                      if (!RegExp(r'^[a-zA-Z \.]+$').hasMatch(value)) {
                        return "Please a valid name!!";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),
                  InputField(
                    controller: _cPasswordController,
                    keyBoardType: TextInputType.visiblePassword,
                    label: "Confirm Password",
                    hint: "Re-enter Password",
                    icon: Icons.lock,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Field is empty!!";
                      }
                      if (value != _passwordController.text) {
                        return "Passwords do not match";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 25),
                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              register();
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 45),
                      backgroundColor: const Color.fromARGB(255, 19, 103, 129),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "Register",
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                  const SizedBox(height: 15),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginPage()),
                      );
                    },
                    child: const Text(
                      "Already have an account? Login",
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
