import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:push_app/firebase_options.dart';
import 'package:push_app/domain/entities/push_message.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

// funcion para manejar notificaciones en background o cuando estan cerradas
// https://firebase.flutter.dev/docs/messaging/usage#background-messages
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  await Firebase.initializeApp();

  print("Handling a background message: ${message.messageId}");
}


class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {

  FirebaseMessaging messaging = FirebaseMessaging.instance;


  NotificationsBloc() : super(NotificationsState()) {


    on<NotificationStatusChanged>(_notificationStatusChanged);
    on<NotificationReceived>(_onPushMessageReceived);

    // verificar el estatus de las notificaciones
    _initialStatusCheck();
    // listener para notificaciones en foreground o primer plano
    _onForegrounndMessage();

  }
  // initFirebaseCM initializes firebase cloud messaging
  static Future<void> initFirebaseCM() async {
     await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  void _notificationStatusChanged(NotificationStatusChanged event, Emitter<NotificationsState> emit)  {
    emit(
      state.copyWith(
        authorizationStatus: event.status,
      )
    );
    _getFCMToken();
  }

  void _initialStatusCheck() async{
    // con esto podemos saber el estado de las notificaciones
    final settings = await messaging.getNotificationSettings();
    add(NotificationStatusChanged(settings.authorizationStatus));
  }

  // obtenemos el token del dispositivo
  // el token es un identificador unico para cada dispositivo por instalacion de la app
  void _getFCMToken() async {
    final settings = await messaging.getNotificationSettings();

    if(settings.authorizationStatus != AuthorizationStatus.authorized) return;
    // obtenemos el token del dispositivo
    // https://firebase.flutter.dev/docs/messaging/usage#requesting-permission-apple--web
    final token = await messaging.getToken();
    print(token);

  }



  // agregar notificacion recibida a la lista de notificaciones
  void _onPushMessageReceived(NotificationReceived event, Emitter<NotificationsState> emit) async {
    emit(
      state.copyWith(
        notifications: [ event.pushMessage, ...state.notifications,]
      )
    );
  }

  // El estaus foreground indica que la app esta en primer plano y recibe notificaciones
  void _onForegrounndMessage() {
    // como es un stream, solo se inicia una vez
    FirebaseMessaging.onMessage.listen(handleRemoteMessage);
  }


  // manejo de la nueva notificacion recibida
  void handleRemoteMessage(RemoteMessage message) {
    // print('Got a message whilst in the foreground!');
    // print('Message data: ${message.data}');
    if (message.notification == null) return;
    
    final notification = PushMessage(
      messageId: message.messageId?.replaceAll(':', '').replaceAll('%', '') ?? '',
      title: message.notification!.title ?? '',
      body: message.notification!.body ?? '',
      sendDate: message.sentTime?.toString() ?? DateTime.now().toString(),
      data: message.data,
      imageUrl: Platform.isAndroid ? message.notification!.android?.imageUrl : message.notification!.apple?.imageUrl,
    );

    // print(notification);

    add(NotificationReceived(notification));
    
  }
  
  void requestPermissions() async {
    // solicita permisos de notificaciones
    // https://firebase.flutter.dev/docs/messaging/usage#requesting-permission-apple--web
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false, // si la app soporta notificaciones en el carro
      criticalAlert: true, //notificaciones urgentes
      provisional: false,
      sound: true,
    );
    add(NotificationStatusChanged(settings.authorizationStatus));
    settings.authorizationStatus;


  }

  PushMessage? getMessageById(String pushMessageId) {
    final exits = state.notifications.any((element)=> element.messageId == pushMessageId);

    if(!exits) return null;

    return state.notifications.firstWhere((element)=> element.messageId == pushMessageId);
  }
}
