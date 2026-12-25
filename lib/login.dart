import 'package:flutter/material.dart';
import 'main.dart';
import 'data.dart';
import 'database.dart';
import 'admin.dart';

class LoginScreen extends StatelessWidget {
  var emailController = TextEditingController();
  var passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: schoolBar('Sign in'),
      body: ListView(
        padding: EdgeInsets.all(24),
        children: [
          Image.asset('images/abq-logo.png', height: 120),
          SizedBox(height: 24),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'School email',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          SizedBox(height: 16),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          SizedBox(height: 20),


          ElevatedButton(
            onPressed: () {
              String email = emailController.text.trim().toLowerCase();
              String password = passwordController.text;

              var found = [];
              for (var a in accounts) {
                if (a[0] == email) {
                  found = a;
                }
              }

              if (email == '') {
                showMessage(context, 'Enter your email address.');
              } else if (email != adminEmail && !email.endsWith(parentDomain)) {
                showMessage(
                  context,
                  'Use your school email: name@parents.abq.edu.om for parents.',
                );
              } else if (password == '') {
                showMessage(context, 'Enter your password.');
              } else if (found.isEmpty || found[1] != password) {
                showMessage(
                  context,
                  'Incorrect email or password. Check them and try again.',
                );
              } else if (found[3] == 'Admin') {
                // the school office
                userRole = 'Admin';
                userEmail = email;
                userName = found[2];
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => AdminHomeScreen()),
                );
              } else {

                userRole = 'Parent';
                userEmail = email;
                userName = found[2];

                myChildren = found[4].split(',');
                chooseStudent(myChildren[0]);

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => MainScreen()),
                );
              }
            },
            child: Text('Sign in'),
          ),
          SizedBox(height: 10),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => RegisterScreen()),
              );
            },
            child: Text('Create an account'),
          ),
        ],
      ),
    );
  }
}

class RegisterScreen extends StatelessWidget {
  var nameController = TextEditingController();
  var emailController = TextEditingController();
  var childController = TextEditingController();
  var passwordController = TextEditingController();
  var password2Controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: schoolBar('Create an account'),
      body: ListView(
        padding: EdgeInsets.all(24),
        children: [
          TextField(
            controller: nameController,
            decoration: InputDecoration(
              labelText: 'Full name',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          SizedBox(height: 16),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'School email',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          SizedBox(height: 16),
          TextField(
            controller: childController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: "Child's Student ID",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          SizedBox(height: 16),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Password (at least 6 characters)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          SizedBox(height: 16),
          TextField(
            controller: password2Controller,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Confirm password',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              String name = nameController.text.trim();
              String email = emailController.text.trim().toLowerCase();
              String child = childController.text.trim();
              String password = passwordController.text;
              String password2 = password2Controller.text;

              bool isParent = email.endsWith(parentDomain) && email != parentDomain;

              bool emailUsed = false;
              for (var a in accounts) {
                if (a[0] == email) {
                  emailUsed = true;
                }
              }

              bool childFound = nameOfStudent(child) != '';

              if (name == '') {
                showMessage(context, 'Enter your full name.');
              } else if (email == '') {
                showMessage(context, 'Enter your school email.');
              } else if (!isParent) {
                showMessage(
                  context,
                  'Use your school email: name@parents.abq.edu.om.',
                );
              } else if (emailUsed) {
                showMessage(context, 'This email is already registered. Go back and sign in.');
              } else if (child == '') {
                showMessage(context, 'Enter the Student ID of your child.');
              } else if (!childFound) {
                showMessage(context, 'No student has this Student ID.');
              } else if (password == '') {
                showMessage(context, 'Enter a password.');
              } else if (password.length < 6) {
                showMessage(context, 'The password must be at least 6 characters.');
              } else if (password != password2) {
                showMessage(context, 'The two passwords are not the same.');
              } else {

                var newAccount = [email, password, name, 'Parent', child];
                accounts.add(newAccount);
                insertAccount(newAccount);

                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (dialogContext) => AlertDialog(
                    title: Text('Account created'),
                    content: Text('You can sign in now with $email'),
                    actions: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          Navigator.pop(context);
                        },
                        child: Text('Go to sign in'),
                      ),
                    ],
                  ),
                );
              }
            },
            child: Text('Register'),
          ),
          SizedBox(height: 10),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('I already have an account'),
          ),
        ],
      ),
    );
  }
}