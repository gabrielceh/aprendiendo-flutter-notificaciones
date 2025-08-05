import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:push_app/config/router/app_router.dart';
import 'package:push_app/config/theme/app_theme.dart';
import 'package:push_app/presentation/blocs/notifications/notifications_bloc.dart';

void main() async{
  // nos aseguramos que los widgets esten inicializados
   WidgetsFlutterBinding.ensureInitialized();
   // manejador de la notificacion en background
   FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
   // inicializamos firebase cloud messaging (notificaciones push) 
   await NotificationsBloc.initFirebaseCM();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_)=> NotificationsBloc(),)
      ], 
      child:MainApp()
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme().getTheme(),
      routerConfig: appRouter,
      builder: (context, child){
        return _HandleNotificationsInteractions(child: child!);
      },
    );
  }
}

// Inteteractuar con la notificacion desde la barra de notificaciones
// Puede estar en un archivo aparte
// https://firebase.flutter.dev/docs/messaging/notifications#handling-interaction
class _HandleNotificationsInteractions extends StatefulWidget {
  final Widget child;

  const _HandleNotificationsInteractions({
    required this.child,
  });

  @override
  State<_HandleNotificationsInteractions> createState() => __HandleNotificationsInteractionsState();
}

class __HandleNotificationsInteractionsState extends State<_HandleNotificationsInteractions> {
   // It is assumed that all messages contain a data field with the key 'type'
  Future<void> setupInteractedMessage() async {
    // Get any messages which caused the application to open from
    // a terminated state.
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();

    // If the message also contains a data property with a "type" of "chat",
    // navigate to a chat screen
    if (initialMessage != null) {
      _handleMessage(initialMessage);
    }

    // Also handle any interaction when the app is in the background via a
    // Stream listener
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);
  }
  
  void _handleMessage(RemoteMessage message) {
    // almacenamos en el bloc
    context.read<NotificationsBloc>().handleRemoteMessage(message);

    // esto es por si tenemos mas validaciones como en el type y hacer algo especifico, como ir a x pantalla o algo asi
    // if (message.data['type'] == 'details') {
    //   Navigator.pushNamed(context, '/push-details/', 
    //     arguments: ChatArguments(message),
    //   );
    // }

    // vamos a la pantalla de detalles
    appRouter.push('/push-details/${message.messageId?.replaceAll(":", '').replaceAll('%', '')}'); 
  }

  @override
  void initState() {
    super.initState();

    // Run code required to handle interacted messages in an async function
    // as initState() must not be async
    setupInteractedMessage();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
