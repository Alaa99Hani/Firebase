import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:alaafirebase2/models/app_user.dart';
import 'package:alaafirebase2/viewmodels/UserState.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserVM extends Cubit<UserState> {
  List<AppUser> users = [];
  FirebaseFirestore _db = FirebaseFirestore.instance;

  UserVM() : super(LoadingUser());


  Future<void> loadUserFromFirebase() async {
    emit(LoadingUser());

    try {
      QuerySnapshot<Map<String, dynamic>> firebaseUser = await _db.collection("users").get();
      List<QueryDocumentSnapshot<Map<String, dynamic>>> userDocuments = firebaseUser.docs;

      users = userDocuments.map((item) => AppUser.fromJSON(item.data())).toList();

      emit(LoadedUser(users: users));
    } catch (error) {
      emit(ErrorUser('Failed to load users'));
    }
  }
}