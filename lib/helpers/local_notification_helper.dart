import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationsHelper{
FlutterLocalNotificationsPlugin plugin=FlutterLocalNotificationsPlugin();
AndroidInitializationSettings andriodSettings =AndroidInitializationSettings("@");
DarwinInitializationSettings iosSetting=DarwinInitializationSettings();
AndroidNotificationDetails andriodDetials=AndroidNotificationDetails("channel1", "defult");

initLocalNotificationd(){
InitializationSettings settings=InitializationSettings(android: andriodSettings,iOS:iosSetting );
}





}
