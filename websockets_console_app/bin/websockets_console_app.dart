import 'dart:io';

import 'package:web_socket_channel/web_socket_channel.dart';

void main() async {

  // Initiate the Handshake (Send HTTP Upgrade Request)
  final channel = WebSocketChannel.connect(
    Uri.parse(
      'wss://demo.piesocket.com/v3/channel_123?api_key=mH7uSYF7sgRjH0WCrSLezqHkKv0Zd6lNCv1Nk7Uo',
    ),
  );

  // Wait for the Channel created (the '101 Switching Protocols' response)
  await channel.ready;
  print('WebSocket connection established.');

  //Send a test message to the server
  channel.sink.add('Hello, WebSocket Server!');

  //Start Listening on the channel for incoming messages (wait till server talks)
  channel.stream.listen((message) => print('Received: $message'));

  

  print('Type messages to send to the WebSocket server (type "exit" to quit):');
  

  // Read from stdin and send messages to the WebSocket server (listen for user input)
  stdin.listen((data) {
    final message = String.fromCharCodes(data).trim();
    if (message.toLowerCase() == 'exit') {

      // Close the WebSocket connection and end program
      channel.sink.close();

      print('WebSocket connection closed.');
      exit(0);
      
    } else {
      // Send the message to the WebSocket server
      channel.sink.add(message);
    }
  });
}
