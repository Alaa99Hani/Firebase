import 'dart:ui';

import 'package:alaafirebase2/helpers/fcm_helper.dart';
import 'package:alaafirebase2/views/screens/add_new_project_screen.dart';
import 'package:alaafirebase2/views/screens/note_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:alaafirebase2/theme/app_theme.dart';
import 'package:alaafirebase2/views/screens/add_edit_task_screen.dart';
import 'package:alaafirebase2/views/screens/home_screen.dart';
import 'package:alaafirebase2/views/screens/login_screen.dart';
import 'package:alaafirebase2/views/screens/project_details_screen.dart';
import 'package:alaafirebase2/views/screens/registration_screen.dart';
import 'package:alaafirebase2/views/screens/splash_screen.dart';
import 'package:alaafirebase2/viewmodels/user_vm.dart';
import 'package:alaafirebase2/viewmodels/project_vm.dart';
import 'package:alaafirebase2/viewmodels/task_vm.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';


Future<void>fcmBackgroundListener(RemoteMessage message) async{

}
void main()async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(fcmBackgroundListener);

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  FCMHelper fcm =FCMHelper()..initFCM();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        BlocProvider(
          create: (context) => UserVM()..loadUserFromFirebase(),
        ),
      ],
      child: MaterialApp(
        title: 'TaskFlow',
        theme: AppTheme.lightTheme,
        initialRoute: '/home',
        routes: {
          '/login': (_) => LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/home': (_) => const HomeScreen(),
          '/splash': (_) => const SplashScreen(),
          '/add_project': (_) => const AddNewProjectScreen(),
          '/project_details': (_) => const ProjectDetailsScreen(),
          '/add_task': (_) => const AddEditTaskScreen(),
          '/note': (_) => const NotePage(),

          // Other screens to be added
        },
      ),
    );
  }
}
