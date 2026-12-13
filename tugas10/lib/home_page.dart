import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _todoController = TextEditingController();
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  void _tambahTugas() {
    final user = _auth.currentUser;
    if(user != null && _todoController.text.trim().isNotEmpty) {
      _firestore
       .collection('users')
       .doc(user.uid)
       .collection('todos')
       .add(
         {
           'task' : _todoController.text.trim(),
           'isDone' : false,
           'createdAt' : Timestamp.now()
         }
       );

       _todoController.clear();
    }
  }

  void _ubahStatus(DocumentReference ref, bool isDone) {
    ref.update({'isDone' : isDone});
  }

  void _hapusTugas(DocumentReference ref) {
    ref.delete();
  }

  @override
  void dispose() {
    _todoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser!;
    return Scaffold(
      appBar: AppBar(
        leading: Icon(Icons.assignment, color: Colors.white,),
        title: Text(
          'Daftar Tugas Anda',
          style: GoogleFonts.montserrat(
            fontWeight: .bold,
            letterSpacing: -1,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _auth.signOut(),
            icon: Icon(Icons.logout),
            padding: EdgeInsets.only(right: 15),
          )
        ],
        foregroundColor: Colors.white,
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                borderRadius: .circular(10),
                color: const Color.fromARGB(255, 209, 209, 209)
              ),
              child: ListTile(
                leading: Icon(Icons.assignment),
                title: Text(
                  'Kelola Tugas',
                  style: GoogleFonts.montserrat(
                    fontWeight: .bold,
                    letterSpacing: -1,
                    fontSize: 20
                  ),
                ),
                subtitle: Text(
                  'Catat Sebagai Reminder',
                  style: GoogleFonts.montserrat(
                    fontSize: 15
                  ),
                ),
              ),
            ),
            SizedBox(height: 10,),
            Card(
              color: const Color.fromARGB(255, 209, 209, 209),
              child: Padding(
                padding: EdgeInsets.all(15),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _todoController,
                        decoration: InputDecoration(
                          hintText: 'Input Tugas',
                          //border: .none,
                          prefixIcon: Icon(Icons.edit, size: 20,)
                        ),
                      )
                    ),
                    IconButton(
                      onPressed: () => _tambahTugas(),
                      icon: Icon(Icons.add_circle, size: 20,)
                    )
                  ],
                ),
              ),
            ),
            SizedBox(height: 15,),
            Text(
              'Daftar Tugas',
              style: GoogleFonts.montserrat(
                fontWeight: .bold,
                letterSpacing: -1,
                fontSize: 25,
              ),
            ),
            SizedBox(height: 15,),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                  .collection('users')
                  .doc(user.uid)
                  .collection('todos')
                  .orderBy('createdAt', descending: true)
                  .snapshots()
                ,
                builder: (context, snapshot) {
                  if(snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                  if(!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text(
                        'Belum Ada Tugas',
                        style: GoogleFonts.montserrat(
                          fontSize: 30,
                          fontWeight: .bold,
                          letterSpacing: -1
                        ),
                      ),
                    );
                  }
                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final bool isDone = data['isDone'] ?? false;
                      return Card(
                        child: ListTile(
                          leading: Checkbox(
                            value: isDone,
                            onChanged: (value) => _ubahStatus(doc.reference, value!),
                          ),
                          title: Text(
                            data['task'],
                            style: GoogleFonts.montserrat(
                              fontSize: 15,
                              decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
                              color: isDone ? Colors.grey : null,
                            ),
                          ),
                          trailing: IconButton(
                            onPressed: () => _hapusTugas(doc.reference),
                            icon: Icon(Icons.delete, color: Colors.red,),
                          ),
                        ),
                      );
                    },
                  );
                },
              )
            )
          ],
        ),
      ),
    );
  }
}