// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: /*Signup()*/ Home(),
//     );
//   }
// }
//
// class Signup extends StatefulWidget {
//   const Signup({super.key});
//
//   @override
//   State<Signup> createState() => _SignupState();
// }
//
// class _SignupState extends State<Signup> {
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           "Signup",
//           style: TextStyle(color: Colors.white, fontSize: 30),
//         ),
//         backgroundColor: Colors.lightBlue,
//         elevation: 15,
//       ),
//       body: Center(
//         child: Container(
//           padding: const EdgeInsets.all(16),
//           margin: const EdgeInsets.all(10),
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.blue, width: 2),
//             borderRadius: BorderRadius.circular(15),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text("Enter a valid Email", style: TextStyle(fontSize: 20)),
//               SizedBox(height: 10),
//               TextField(
//                 controller: _emailController,
//                 decoration: const InputDecoration(
//                   labelText: "Enter your Email",
//                   border: OutlineInputBorder(),
//                   hintText: 'example@gmail.com',
//                 ),
//               ),
//               SizedBox(height: 40),
//               Text("Enter a strong password", style: TextStyle(fontSize: 20)),
//               SizedBox(height: 10),
//               TextField(
//                 controller: _passwordController,
//                 obscureText: true,
//                 decoration: const InputDecoration(
//                   labelText: "Enter your Password",
//                   border: OutlineInputBorder(),
//                   hintText: 'ex@mp1e',
//                 ),
//               ),
//               SizedBox(height: 30),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   ElevatedButton(
//                     onPressed: _signup,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.lightBlueAccent,
//                       foregroundColor: Colors.white,
//                       padding: EdgeInsets.symmetric(
//                         vertical: 10,
//                         horizontal: 20,
//                       ),
//                     ),
//                     child: Text("Signup"),
//                   ),
//                   SizedBox(width: 15),
//                   Text(
//                     "Already hava an account?",
//                     style: TextStyle(color: Colors.grey, fontSize: 15),
//                   ),
//                   SizedBox(width: 10),
//                   GestureDetector(
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => Login()),
//                       );
//                     },
//                     child: Text(
//                       "Login",
//                       style: TextStyle(
//                         color: Colors.blue,
//                         fontWeight: FontWeight.bold,
//                         decoration: TextDecoration.underline,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<void> _signup() async {
//     try {
//       String email = _emailController.text;
//       String password = _passwordController.text;
//
//       UserCredential userCredential = await _auth
//           .createUserWithEmailAndPassword(email: email, password: password);
//
//       await userCredential.user!.sendEmailVerification();
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Verification email sent! Please check your inbox."),
//         ),
//       );
//
//       await _checkEmailVerificationLink();
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
//       print(e.toString());
//     }
//   }
//
//   Future<void> _checkEmailVerificationLink() async {
//     try {
//       String? emailLink = Uri.base.queryParameters['oobCode'];
//       if (emailLink != null) {
//         await FirebaseAuth.instance.checkActionCode(emailLink);
//         await FirebaseAuth.instance.applyActionCode(emailLink);
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Your email has been successfully verified.")),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error verifying email: ${e.toString()}")),
//       );
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     FirebaseAuth.instance.authStateChanges().listen((User? user) {
//       if (user != null && user.emailVerified) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("Email verified successfully!")));
//       }
//     });
//   }
// }
//
// class Login extends StatefulWidget {
//   const Login({super.key});
//
//   @override
//   State<Login> createState() => _LoginState();
// }
//
// class _LoginState extends State<Login> {
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           "Login",
//           style: TextStyle(color: Colors.white, fontSize: 30),
//         ),
//         backgroundColor: Colors.lightBlue,
//         elevation: 15,
//       ),
//       body: Center(
//         child: Container(
//           padding: const EdgeInsets.all(16),
//           margin: const EdgeInsets.all(10),
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.blue, width: 2),
//             borderRadius: BorderRadius.circular(15),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text("Enter your Email", style: TextStyle(fontSize: 20)),
//               SizedBox(height: 10),
//               TextField(
//                 controller: _emailController,
//                 decoration: const InputDecoration(
//                   labelText: "Enter your Email",
//                   border: OutlineInputBorder(),
//                   hintText: 'Email',
//                 ),
//               ),
//               SizedBox(height: 40),
//               Text("Enter your password", style: TextStyle(fontSize: 20)),
//               SizedBox(height: 10),
//               TextField(
//                 controller: _passwordController,
//                 obscureText: true,
//                 decoration: const InputDecoration(
//                   labelText: "Enter your Password",
//                   border: OutlineInputBorder(),
//                   hintText: 'Password',
//                 ),
//               ),
//               SizedBox(height: 30),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   ElevatedButton(
//                     onPressed: () {
//                       _login();
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.lightBlueAccent,
//                       foregroundColor: Colors.white,
//                       padding: EdgeInsets.symmetric(
//                         vertical: 10,
//                         horizontal: 20,
//                       ),
//                     ),
//                     child: Text("Login"),
//                   ),
//                   SizedBox(width: 15),
//                   Text(
//                     "Don't have an account?",
//                     style: TextStyle(color: Colors.grey, fontSize: 15),
//                   ),
//                   SizedBox(width: 10),
//                   GestureDetector(
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (context) => Signup()),
//                       );
//                     },
//                     child: Text(
//                       "Signup",
//                       style: TextStyle(
//                         color: Colors.blue,
//                         fontWeight: FontWeight.bold,
//                         decoration: TextDecoration.underline,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<void> _login() async {
//     try {
//       String email = _emailController.text;
//       String password = _passwordController.text;
//
//       UserCredential userCredential = await _auth.signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
//
//       if (userCredential.user != null) {
//         // Login was successful, navigate to home screen
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("Login successful")));
//
//         // Navigate to home screen
//       } else {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text("User not found")));
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
//       print(e.toString());
//     }
//   }
// }
//
// class Home extends StatefulWidget {
//   const Home({super.key});
//
//   @override
//   State<Home> createState() => _HomeState();
// }
//
// class _HomeState extends State<Home> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: PreferredSize(
//         preferredSize: Size.fromHeight(70),
//         child: AppBar(
//           title: Row(
//             mainAxisAlignment: MainAxisAlignment.start,
//             children: [
//               IconButton(
//                 icon: Icon(Icons.menu_rounded, color: Colors.blue),
//                 onPressed: () {},
//               ),
//               SizedBox(width: 10),
//               Text(
//                 "App",
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   color: Colors.blue,
//                 ),
//               ),
//               Spacer(),
//               Material(
//                 elevation: 2,
//                 borderRadius: BorderRadius.circular(30),
//                 child: Container(
//                   padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: Color.fromRGBO(211, 211, 211, 1),
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                   child: SizedBox(
//                     width: 112,
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           "angry",
//                           style: TextStyle(color: Colors.blueGrey, fontSize: 18),
//                         ),
//                         SizedBox(width: 10),
//                         Transform.translate(
//                           offset: Offset(9, 0),
//                           child: CircleAvatar(
//                             radius: 20,
//                             backgroundColor: Colors.transparent,
//                             child: Container(
//                                 width: 40,
//                                 height: 40,
//                                 decoration: BoxDecoration(
//                                   border: Border.all(color: Colors.blueGrey, width: 2),
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: Icon(Icons.handshake_sharp, size: 24)),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       body: ListView(
//         children: [
//           ListTile(
//             title: Text('Beautiful C. Cat', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             subtitle: Text('How are you, sweetly?', style: TextStyle(fontSize: 16, color: Colors.grey)),
//             leading: CircleAvatar(
//               backgroundImage: AssetImage('assets/images/cat.png'),
//               radius: 30,
//             ),
//             isThreeLine: true,
//             trailing: SizedBox(
//               width: 125,
//               child: Align(
//                 alignment: Alignment.centerRight,
//                 child: Container(
//                   padding: EdgeInsets.symmetric(horizontal: 13.75, vertical: 5.16),
//                   decoration: BoxDecoration(
//                     color: Colors.grey,
//                     borderRadius: BorderRadius.circular(100),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Text(
//                           "angry",
//                           style: TextStyle(color: Colors.white, fontSize: 15),
//                         ),
//                       ),
//                       SizedBox(width: 8),
//                       Transform.translate(
//                         offset: Offset(7, 0),
//                         child: CircleAvatar(
//                           radius: 18,
//                           backgroundColor: Colors.blueGrey,
//                           child: Icon(Icons.handshake_sharp, size: 20),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Divider(
//             indent: 40,
//             endIndent: 40,
//           ),
//           ListTile(
//             title: Text('Beautiful C. Cat', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             subtitle: Text('How are you, sweetlyایا?', style: TextStyle(fontSize: 16, color: Colors.grey)),
//             leading: CircleAvatar(
//               backgroundImage: AssetImage('assets/images/cat.png'),
//               radius: 30,
//             ),
//             isThreeLine: true,
//             trailing: SizedBox(
//               width: 125,
//               child: Align(
//                 alignment: Alignment.centerRight,
//                 child: Container(
//                   padding: EdgeInsets.symmetric(horizontal: 13.75, vertical: 5.16),
//                   decoration: BoxDecoration(
//                     color: Colors.grey,
//                     borderRadius: BorderRadius.circular(100),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Text(
//                           "angry",
//                           style: TextStyle(color: Colors.white, fontSize: 15),
//                         ),
//                       ),
//                       SizedBox(width: 8),
//                       Transform.translate(
//                         offset: Offset(7, 0),
//                         child: CircleAvatar(
//                           radius: 18,
//                           backgroundColor: Colors.blueGrey,
//                           child: Icon(Icons.handshake_sharp, size: 20),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Divider(
//             indent: 40,
//             endIndent: 40,
//           ),
//           ListTile(
//             title: Text('Beautiful C. Cat', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             subtitle: Text('How are you, sweetlyایا?', style: TextStyle(fontSize: 16, color: Colors.grey)),
//             leading: CircleAvatar(
//               backgroundImage: AssetImage('assets/images/cat.png'),
//               radius: 30,
//             ),
//             isThreeLine: true,
//             trailing: SizedBox(
//               width: 125,
//               child: Align(
//                 alignment: Alignment.centerRight,
//                 child: Container(
//                   padding: EdgeInsets.symmetric(horizontal: 13.75, vertical: 5.16),
//                   decoration: BoxDecoration(
//                     color: Colors.grey,
//                     borderRadius: BorderRadius.circular(100),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Text(
//                           "angry",
//                           style: TextStyle(color: Colors.white, fontSize: 15),
//                         ),
//                       ),
//                       SizedBox(width: 8),
//                       Transform.translate(
//                         offset: Offset(7, 0),
//                         child: CircleAvatar(
//                           radius: 18,
//                           backgroundColor: Colors.blueGrey,
//                           child: Icon(Icons.handshake_sharp, size: 20),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Divider(
//             indent: 40,
//             endIndent: 40,
//           ),
//           ListTile(
//             title: Text('Beautiful C. Cat', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             subtitle: Text('How are you, sweetlyایا?', style: TextStyle(fontSize: 16, color: Colors.grey)),
//             leading: CircleAvatar(
//               backgroundImage: AssetImage('assets/images/cat.png'),
//               radius: 30,
//             ),
//             isThreeLine: true,
//             trailing: SizedBox(
//               width: 125,
//               child: Align(
//                 alignment: Alignment.centerRight,
//                 child: Container(
//                   padding: EdgeInsets.symmetric(horizontal: 13.75, vertical: 5.16),
//                   decoration: BoxDecoration(
//                     color: Colors.grey,
//                     borderRadius: BorderRadius.circular(100),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Text(
//                           "angry",
//                           style: TextStyle(color: Colors.white, fontSize: 15),
//                         ),
//                       ),
//                       SizedBox(width: 8),
//                       Transform.translate(
//                         offset: Offset(7, 0),
//                         child: CircleAvatar(
//                           radius: 18,
//                           backgroundColor: Colors.blueGrey,
//                           child: Icon(Icons.handshake_sharp, size: 20),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//
//         ],
//       ),
//       floatingActionButton: SizedBox(
//         width: 70,
//         height: 70,
//         child: FloatingActionButton(
//           onPressed: () {},
//           backgroundColor: Colors.blue,
//           shape: CircleBorder(),
//           child: Icon(Icons.add, size: 35, color: Colors.white),
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'widgets/chat_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My App',
      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/home': (context) => const HomeScreen(),
        '/chat': (context) => const ChatScreen(partnerUid: '1')
      },
    );
  }
}

