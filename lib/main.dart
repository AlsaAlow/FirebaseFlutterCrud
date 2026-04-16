import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A73E8)),
      fontFamily: 'Roboto',
    ),
    home: MyApp(),
  ));
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? studentName, studentID, programStudi;
  double? studentGPA;

  final _nameController = TextEditingController();
  final _idController = TextEditingController();
  final _prodiController = TextEditingController();
  final _gpaController = TextEditingController();

  getName(name) => this.studentName = name;
  getStudentID(id) => this.studentID = id;
  getProgramStudi(p) => this.programStudi = p;
  getGPA(gpa) {
    try { this.studentGPA = double.parse(gpa); } catch (_) {}
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(12),
      ),
    );
  }

  createData() {
    if (studentName == null || studentName!.isEmpty) {
      _showSnackBar("Please enter a name first", Colors.red);
      return;
    }
    DocumentReference ref =
        FirebaseFirestore.instance.collection("Students").doc(studentName);
    Map<String, dynamic> students = {
      "studentName": studentName,
      "studentID": studentID,
      "programStudi": programStudi,
      "studentGPA": studentGPA,
    };
    ref.set(students).whenComplete(() {
      _showSnackBar("$studentName created successfully!", const Color(0xFF34A853));
    });
  }

  readData() {
    if (studentName == null || studentName!.isEmpty) {
      _showSnackBar("Please enter a name to read", Colors.orange);
      return;
    }
    FirebaseFirestore.instance
        .collection("Students")
        .doc(studentName)
        .get()
        .then((doc) {
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        _showSnackBar(
            "Found: ${data['studentName']} | GPA: ${data['studentGPA']}",
            const Color(0xFF1A73E8));
      } else {
        _showSnackBar("Student not found", Colors.red);
      }
    });
  }

  updateData() {
    if (studentName == null || studentName!.isEmpty) {
      _showSnackBar("Please enter a name to update", Colors.orange);
      return;
    }
    DocumentReference ref =
        FirebaseFirestore.instance.collection("Students").doc(studentName);
    Map<String, dynamic> students = {
      "studentName": studentName,
      "studentID": studentID,
      "programStudi": programStudi,
      "studentGPA": studentGPA,
    };
    ref.set(students).whenComplete(() {
      _showSnackBar("$studentName updated successfully!", Colors.orange);
    });
  }

  deleteData() {
    if (studentName == null || studentName!.isEmpty) {
      _showSnackBar("Please enter a name to delete", Colors.red);
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Confirm Delete"),
        content: Text("Delete $studentName?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              FirebaseFirestore.instance
                  .collection("Students")
                  .doc(studentName)
                  .delete()
                  .whenComplete(() {
                _showSnackBar("$studentName deleted", Colors.red);
                Navigator.pop(ctx);
              });
            },
            child: Text("Delete"),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Function(String) onChanged,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF1A73E8), size: 20),
          filled: true,
          fillColor: const Color(0xFFF8F9FF),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1A73E8), width: 2),
          ),
          labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3.0),
        child: ElevatedButton.icon(
          icon: Icon(icon, size: 14),
          label: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: onPressed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: Column(
        children: [
          // Gradient Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              bottom: 20,
              left: 20,
              right: 20,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1A73E8), Color(0xFF0D47A1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.school_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Kelompok Trinity",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Firebase Student Manager",
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Form Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 20,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A73E8),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              "Student Information",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A2E),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildTextField(
                          controller: _nameController,
                          label: 'Nama',
                          hint: 'Masukkan Nama Anda',
                          icon: Icons.person_outline_rounded,
                          onChanged: getName,
                        ),
                        _buildTextField(
                          controller: _idController,
                          label: 'Student ID',
                          hint: 'Masukkan Student ID Anda',
                          icon: Icons.badge_outlined,
                          onChanged: getStudentID,
                          keyboardType: TextInputType.number,
                        ),
                        _buildTextField(
                          controller: _prodiController,
                          label: 'Program Studi',
                          hint: 'Masukkan Program Studi Anda',
                          icon: Icons.menu_book_outlined,
                          onChanged: getProgramStudi,
                        ),
                        _buildTextField(
                          controller: _gpaController,
                          label: 'GPA',
                          hint: 'Masukkan GPA Anda (e.g. 3.75)',
                          icon: Icons.star_outline_rounded,
                          onChanged: getGPA,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                        ),
                        const SizedBox(height: 12),
                        // Action Buttons
                        Row(
                          children: [
                            _buildActionButton(
                              label: 'Create',
                              color: const Color(0xFF34A853),
                              icon: Icons.add_circle_outline,
                              onPressed: createData,
                            ),
                            _buildActionButton(
                              label: 'Read',
                              color: const Color(0xFF1A73E8),
                              icon: Icons.search_rounded,
                              onPressed: readData,
                            ),
                            _buildActionButton(
                              label: 'Update',
                              color: const Color(0xFFFB8C00),
                              icon: Icons.edit_outlined,
                              onPressed: updateData,
                            ),
                            _buildActionButton(
                              label: 'Delete',
                              color: const Color(0xFFEA4335),
                              icon: Icons.delete_outline_rounded,
                              onPressed: deleteData,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Student List Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        // Table Header
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF1A73E8), Color(0xFF0D47A1)],
                            ),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(20),
                              topRight: Radius.circular(20),
                            ),
                          ),
                          child: Row(
                            children: const [
                              Expanded(
                                flex: 3,
                                child: Text("Name",
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text("Student ID",
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text("Prodi",
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text("GPA",
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                              ),
                            ],
                          ),
                        ),

                        // Table Rows
                        SizedBox(
                          height: 260,
                          child: StreamBuilder(
                            stream: FirebaseFirestore.instance
                                .collection("Students")
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return const Center(
                                  child: CircularProgressIndicator(color: Color(0xFF1A73E8)),
                                );
                              }
                              if (snapshot.data!.docs.isEmpty) {
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.inbox_rounded, size: 40, color: Colors.grey.shade300),
                                      const SizedBox(height: 8),
                                      Text("No students yet",
                                          style: TextStyle(color: Colors.grey.shade400)),
                                    ],
                                  ),
                                );
                              }
                              return ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: snapshot.data!.docs.length,
                                itemBuilder: (context, index) {
                                  DocumentSnapshot doc = snapshot.data!.docs[index];
                                  final isEven = index % 2 == 0;
                                  return Container(
                                    color: isEven
                                        ? const Color(0xFFF8F9FF)
                                        : Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 10),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            doc["studentName"]?.toString() ?? "",
                                            style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: Color(0xFF1A1A2E)),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            doc["studentID"]?.toString() ?? "",
                                            style: TextStyle(
                                                fontSize: 12, color: Colors.grey.shade600),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            doc["programStudi"]?.toString() ?? "",
                                            style: TextStyle(
                                                fontSize: 12, color: Colors.grey.shade600),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 1,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF1A73E8).withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              doc["studentGPA"]?.toString() ?? "",
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF1A73E8),
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}