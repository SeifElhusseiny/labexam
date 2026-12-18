
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'firebase_options.dart';
import 'app.dart';
import 'db/sqlite_appointment_store.dart';
import 'services/firebase_auth_service.dart';
import 'services/http_doctor_api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SQLite for Chrome / Flutter Web.
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  // Initialize Firebase.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MediBookApp(
      auth: FirebaseAuthService(),
      api: HttpDoctorApi(),
      store: SqliteAppointmentStore(),
    ),
  );
}
