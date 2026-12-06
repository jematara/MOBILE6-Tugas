import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
   
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            Icon(
              Icons.account_circle,
              size: 80,
              color: Colors.blue,
            ),
            SizedBox(height: 15),
            Text(
              'Welcome',
              style: GoogleFonts.montserrat(
                fontWeight: .bold,
                letterSpacing: -1
              ),
            ),
            SizedBox(height: 15),
            Text(
              user?.email ?? 'Email Tidak Tersedia',
              style: GoogleFonts.montserrat(
                fontWeight: .bold,
                letterSpacing: -1
              ),
            ),
            SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: () {
                FirebaseAuth.instance.signOut();
              },
              icon: Icon(Icons.logout),
              label: Text(
                'Logout',
                style: GoogleFonts.montserrat(
                  fontWeight: .bold,
                  letterSpacing: -1
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}