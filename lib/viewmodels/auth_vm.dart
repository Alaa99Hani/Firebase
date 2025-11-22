import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthVM
{
  FirebaseAuth _auth= FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Register user with email/password
  Future<User?> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;

      if (user != null) {
        await Future.delayed(const Duration(milliseconds: 500));
        await _db.collection("users").doc(user.uid).set({
          "id": user.uid,
          "name": fullName,
          "email": email,
          "createdAt": FieldValue.serverTimestamp(), // optional: track creation time
        });

        print("✅ User added to Firestore: ${user.uid}");
      }

      return user;
    } on FirebaseAuthException catch (e) {
      print("❌ Firebase Auth Error: ${e.code} - ${e.message}");
      rethrow;
    } catch (e) {
      print("❌ Firestore or other error: $e");
      rethrow;
    }
  }


  Future<UserCredential?> login ({required String Email , required String Password })async
  {
    try{
      return  await _auth.signInWithEmailAndPassword(email: Email, password: Password);

    } catch(ex)
    {
      print("Error login : ${ex}");
      return null;
    }
  }

  Future<UserCredential?> createAccountbyGoogle() async {
    try
    {
      GoogleSignInAccount? googleAccount = await GoogleSignIn().signIn();
      if (googleAccount != null) {
        GoogleSignInAuthentication googleSignInAuthentication =
        await googleAccount.authentication;
        OAuthCredential credential = GoogleAuthProvider.credential(
          idToken: googleSignInAuthentication.idToken,
          accessToken: googleSignInAuthentication.accessToken,
        );
        return  _auth.signInWithCredential(credential);
      }

    }catch(ex)
    {
      print("Error login by google account : ${ex}");
      return null;
    }


  }
/*
  Future<UserCredential?> Register ({required String Fullname, required String Email, required String pass})async
  {

    try{
      UserCredential userCredential= await _auth.createUserWithEmailAndPassword(email: Email, password: pass);
      if (userCredential.user != null )
      {
        FirebaseFirestore _db = FirebaseFirestore.instance;
        _db.collection("users").add(
            {
              "id": _auth.currentUser!.uid,
              "email":_auth.currentUser!.email,
              "password":pass,
              "name":Fullname

            }
        );

      }
      return userCredential;
    } catch(ex)
    {
      print("Error login : ${ex}");
      return null;
    }
  }
*/

}
