import 'package:firebase_messaging/firebase_messaging.dart';

class FCMHelper{

  FirebaseMessaging fcm =FirebaseMessaging.instance;
  Future initFCM() async{
    fcm.requestPermission(
      alert: true,
      sound: true,
      badge: true
    );
    String? appToken= await fcm.getToken();
    print("FCM Token: $appToken");

  }


  HandelFCM(){
  FirebaseMessaging.onMessage.listen((RemoteMessage message){

  });
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message){
  });

  }
}