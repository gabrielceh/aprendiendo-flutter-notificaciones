class PushMessage{
  final String messageId;
  final String title;
  final String body;
  final String? imageUrl;
  final String sendDate;
  final Map<String, dynamic>? data;

  PushMessage({
    required this.messageId, 
    required this.title, 
    required this.body, 
    required this.imageUrl, 
    required this.sendDate, 
    required this.data
  });

  @override
  String toString() {
    return '''
    PushMessage: 
    {
      mesageId:  $messageId,
      title:     $title,
      body:      $body,
      imageUrl:  $imageUrl,
      sendDate:  $sendDate,
      data:      $data 
    }
    ''';
  }


}