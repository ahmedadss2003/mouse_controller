import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

class MouseControlScreen extends StatefulWidget {
  @override
  State<MouseControlScreen> createState() => _MouseControlScreenState();
}

class _MouseControlScreenState extends State<MouseControlScreen>
    with TickerProviderStateMixin {
  late IO.Socket socket;
  double mouseX = 0, mouseY = 0;
  bool isConnected = false;
  late AnimationController _rippleController;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    connectToServer();
  }

  void connectToServer() {
    socket = IO.io(
      'http://192.168.1.3:5000',
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );
    socket.connect();
    socket.onConnect((_) => setState(() => isConnected = true));
    socket.onDisconnect((_) => setState(() => isConnected = false));
  }

  void sendClick(String event) {
    socket.emit(event);
    _rippleController.forward().then((_) => _rippleController.reverse());
  }

  void sendMove(double x, double y) =>
      socket.emit('move_mouse', {'x': x, 'y': y});

  @override
  void dispose() {
    _rippleController.dispose();
    socket.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D1117),
      appBar: AppBar(
        title: Text(
          "Mouse Controller",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Color(0xFF161B22),
        elevation: 0,
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16),
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isConnected ? Color(0xFF238636) : Color(0xFFDA3633),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isConnected ? "Connected" : "Offline",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              margin: EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF21262D), Color(0xFF161B22)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Color(0xFF30363D), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: GestureDetector(
                onPanUpdate: (details) {
                  mouseX += details.delta.dx * 2;
                  mouseY += details.delta.dy * 2;
                  sendMove(mouseX, mouseY);
                },
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.mouse, size: 48, color: Color(0xFF58A6FF)),
                          SizedBox(height: 12),
                          Text(
                            "اسحب هنا لتحريك الماوس",
                            style: TextStyle(
                              color: Color(0xFF8B949E),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Drag to move cursor",
                            style: TextStyle(
                              color: Color(0xFF6E7681),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _rippleController,
                      builder:
                          (context, child) =>
                              _rippleController.value > 0
                                  ? Positioned.fill(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Color(0xFF58A6FF).withOpacity(
                                            1 - _rippleController.value,
                                          ),
                                          width: 3,
                                        ),
                                      ),
                                    ),
                                  )
                                  : SizedBox(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: _buildButton(
                    "Left Click",
                    Icons.touch_app,
                    Color(0xFF238636),
                    () => sendClick('left_click'),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildButton(
                    "Right Click",
                    Icons.radio_button_checked,
                    Color(0xFFDA3633),
                    () => sendClick('right_click'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
    String text,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return Container(
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          shadowColor: color.withOpacity(0.3),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20),
            SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
