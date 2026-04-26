import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'homepage.dart';
import 'login_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {

  void initState() {
    super.initState();
    Timer(Duration(seconds: 2), ()async {
      SharedPreferences prefs=await SharedPreferences.getInstance();
      String uid=prefs.getString("uid")??" ";

      Widget nextpage=LoginPage();
      if(uid.isNotEmpty){
        nextpage=HomePage();
      }

      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => LoginPage()));
      });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
body: Column(
mainAxisAlignment: MainAxisAlignment.center,
  children: [
    Center(child: Image.asset("assets/images/ic_logo.png",height: 150,width: 150,)),
    Center(
      child: Text("Note",style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 25
      ),),
    )
  ],
),
    );
  }
}
