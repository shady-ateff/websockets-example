import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status; // ⚠️ Important for clean closing

void main() {
  runApp(const MaterialApp(home: WebSocketSessionScreen()));
}

class WebSocketSessionScreen extends StatefulWidget {
  const WebSocketSessionScreen({super.key});

  @override
  WebSocketSessionScreenState createState() => WebSocketSessionScreenState();
}

class WebSocketSessionScreenState extends State<WebSocketSessionScreen> {
  final TextEditingController _controller = TextEditingController();
  
  // 1. Define the Channel (The Pipe)
  // We use 'late' because we can't open the connection before initState.
  late WebSocketChannel channel;

  @override
  void initState() {
    super.initState();
    // 2. Initiate the Handshake (Start Connection)
    // This sends the HTTP Upgrade Request to the server.
    channel = WebSocketChannel.connect(
      Uri.parse(
        'wss://demo.piesocket.com/v3/channel_123?api_key=mH7uSYF7sgRjH0WCrSLezqHkKv0Zd6lNCv1Nk7Uo',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("WebSocket Chat Demo")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // 3. The Listener (StreamBuilder)
            // Instead of manually calling setState(), StreamBuilder listens to the faucet (Stream).
            Expanded(
              child: StreamBuilder(
                stream: channel.stream, // The Stream (Source of data)
                builder: (context, snapshot) {
                  // This builder runs EVERY time a new packet arrives.
                  
                  // 'snapshot' is like a single frame/screenshot of the data stream.
                  if (snapshot.hasData) {
                    return Center(
                      child: Text(
                        "Server Says: ${snapshot.data}",
                        style: const TextStyle(
                          fontSize: 24, 
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    );
                  } else {
                    // No water in the pipe yet? Show loading/waiting.
                    return const Center(child: Text("Waiting for messages..."));
                  }
                },
              ),
            ),

            // Input Area
            TextField(
              controller: _controller,
              decoration: const InputDecoration(labelText: "Send a message"),
            ),
            const SizedBox(height: 10),
            
            ElevatedButton(
              onPressed: () {
                if (_controller.text.isNotEmpty) {
                  // 4. The Speaker (Sink)
                  // We use .add() to send data through the pipe to the server.
                  channel.sink.add(_controller.text);
                  _controller.clear(); // Clear input for UX
                }
              },
              child: const Text("Send via WebSocket"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // 5. Clean Up (Hang up the phone)
    // Always close the connection to prevent memory leaks and battery drain.
    // 'normalClosure' (Code 1000) tells the server we are closing intentionally. 
    channel.sink.close(status.normalClosure);
    // ⚠️ CRITICAL NOTE: 
    // If you use channel.sink.close() without arguments, it sends code 1001 (Going Away).
    // This causes a CRASH on Windows & Desktop apps because the VM is strict. 
    // Always use status.normalClosure (1000) for safety.
    
    _controller.dispose();
    super.dispose();
  }
}