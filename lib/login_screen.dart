import 'package:book_library/auth_service.dart';
import 'package:book_library/register_screen.dart';
import 'package:flutter/material.dart';
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;


  @override
  void dispose() {
    // TODO: implement dispose
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login()async{
    if(!_formKey.currentState!.validate())return;
    setState(()=> _isLoading = true);
  try{

    await _authService.login(username: _usernameController.text.trim(),
        password: _passwordController.text);

    if (mounted){
      Navigator.of(context).pushReplacementNamed('/books');
    }
  }catch(e){
    setState(()=> _isLoading = false);
    if(mounted){
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content:
          Text(e.toString().replaceAll('Exception: ', ''),
          ),
            backgroundColor: Colors.red,
          ),
      );
    }
  }



  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                    Icon(Icons.book,
                      size: 80
                      ,color: Theme.of(context).primaryColor),
                      const SizedBox(height: 16),
                      Text('Book Library',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.grey[600]
                      ),
                      ),
                      const SizedBox(height: 8),
                      Text('Login To Your Account',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.grey[600]
                      ),
                      ),
                      const SizedBox(height: 48),
                      TextFormField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: 'Username',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)
                          ),
                        ),
                        validator: (value){
                          if (value==null || value.isEmpty){
                            return 'Please Enter Your UserName';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                              onPressed: (){
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              icon: Icon(_obscurePassword ?
                                Icons.visibility : Icons.visibility_off),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)
                          ),
                        ),
                        validator: (value){
                          if(value==null || value.isEmpty){
                            return 'Please Enter Your Password';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                        SizedBox(
                          height: 50,
                          child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)
                                )
                              ),
                              child: _isLoading ?
                                      const SizedBox(height: 20,
                                      width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      ) : const Text('Login',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold
                              ),
                              ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Dont have an account?',
                          style: TextStyle(
                              color: Colors.grey[600])),
                          TextButton(
                              onPressed: () {
                                Navigator.push(context,
                                  MaterialPageRoute(
                                    builder: (context) => RegisterScreen(),
                                  ),
                                );
                              },
                              child: Text('Register',
                                style: TextStyle(fontWeight: FontWeight.bold))
                          ),
                        ],
                      )
                    ],
                  ),
              ),
            ),
      ),
      ),
    );
  }
}
