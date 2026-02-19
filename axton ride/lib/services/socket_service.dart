import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  late IO.Socket socket;

  void connect() {
    socket = IO.io(
      'http://localhost:3000',
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    socket.connect();
  }

  void requestTrip(Map tripData) {
    socket.emit("request_trip", tripData);
  }

  void listenDriverLocation(Function(dynamic) callback) {
    socket.on("driver_location_update", callback);
  }

  void listenTripAccepted(Function(dynamic) callback) {
    socket.on("trip_accepted", callback);
  }
}
