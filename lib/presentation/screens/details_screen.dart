import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:push_app/domain/entities/push_message.dart';
import 'package:push_app/presentation/blocs/notifications/notifications_bloc.dart';

class DetailsScreen extends StatelessWidget {

  final String pushMessageId;
  

  const DetailsScreen({
    super.key, 
    required this.pushMessageId
  });

  @override
  Widget build(BuildContext context) {

    final PushMessage? message = context.watch<NotificationsBloc>().getMessageById(pushMessageId);

    return Scaffold(
      appBar: AppBar(
        title: Text('Detalles puesh'),
      ),

      body: (message != null) 
        ? _DetailsView(message: message) 
        : const Center(child: Text('Notificacion no encontrada')),
    );
  }
}

class _DetailsView extends StatelessWidget {

  final PushMessage message;

  const _DetailsView({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {

    final textStyles = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 20.0),
      child: Column(
        spacing: 30,
        children: [
          if(message.imageUrl != null)
            Image.network(
              message.imageUrl!,
              fit: BoxFit.cover,
            ),
          
          Text(message.title, style: textStyles.titleMedium,),
          Text(message.body,style: textStyles.bodyMedium,),

          Divider(),
          Text(message.data.toString())
        ],
      ),
    );
  }
}