// ignore_for_file: constant_identifier_names, avoid_print

import 'dart:io';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:tasbeeh/providers/data.dart';

class MQTTUtil {
  MqttServerClient client =
      MqttServerClient('io.alithistech.com', 'TasbeehApp');
  // MqttServerClient('127.0.0.1', 'TasbeehApp');

  Map<String, List<MQTTInstance>> subscribers = {};

  MQTTUtil() {
    /// Set the correct MQTT protocol for mosquito
    client.setProtocolV311();

    /// If you intend to use a keep alive you must set it here otherwise keep alive will be disabled.
    client.keepAlivePeriod = 20;

    client.autoReconnect = true;

    client.resubscribeOnAutoReconnect = true;

    /// Add the successful connection callback
    client.onConnected = onConnected;

    client.port = 1883;

    /// Create a connection message to use or use the default one. The default one sets the
    /// client identifier, any supplied username/password and clean session,
    /// an example of a specific one below.
    final connMess = MqttConnectMessage()
        .withClientIdentifier('TasbeehApp')
        // .withWillTopic(
        //     'willtopic') // If you set this you must set a will message
        // .withWillMessage('My Will message')
        .startClean() // Non persistent session for testing
        .withWillQos(MqttQos.atMostOnce);
    print('EXAMPLE::Mosquitto client connecting....');
    client.connectionMessage = connMess;

    /// Connect the client, any errors here are communicated by raising of the appropriate exception. Note
    /// in some circumstances the broker will just disconnect us, see the spec about this, we however will
    /// never send malformed messages.
    try {
      print('EXAMPLE::Mosquitto client connecting....');
      client.connect("mqtt", "Mummy@123");
    } on NoConnectionException catch (e) {
      // Raised by the client when connection fails.
      print('EXAMPLE::client exception - $e');
      client.disconnect();
    } on SocketException catch (e) {
      // Raised by the socket layer
      print('EXAMPLE::socket exception - $e');
      client.disconnect();
    }
  }

  bool isConnected() {
    return client.connectionStatus!.state == MqttConnectionState.connected;
  }

  void onConnected() {
    /// The client has a change notifier object(see the Observable class) which we then listen to to get
    /// notifications of published updates to each subscribed topic.
    // client.updates.listen((List<MqttReceivedMessage<MqttMessage>> c) {
    //   final recMess = c[0].payload as MqttPublishMessage;
    //   final pt =
    //       MqttPublishPayload.bytesToStringAsString(recMess.payload.message);

    //   /// The above may seem a little convoluted for users only interested in the
    //   /// payload, some users however may be interested in the received publish message,
    //   /// lets not constrain ourselves yet until the package has been in the wild
    //   /// for a while.
    //   /// The payload is a byte buffer, this will be specific to the topic
    //   print(
    //       'EXAMPLE::Change notification:: topic is <${c[0].topic}>, payload is <-- $pt -->');
    //   print('');
    // });

    print('EXAMPLE::Connected....');

    client.subscribe(Data.TOPIC_CURRENT_COUNT, MqttQos.atMostOnce);
    client.subscribe(Data.TOPIC_TARGET_COUNT, MqttQos.atMostOnce);
    client.subscribe(Data.TOPIC_DAY_COUNT, MqttQos.atMostOnce);
    client.subscribe(Data.TOPIC_TOTAL_COUNT, MqttQos.atMostOnce);

    // / If needed you can listen for published messages that have completed the publishing
    // / handshake which is Qos dependant. Any message received on this stream has completed its
    // / publishing handshake with the broker.
    final dynamic stream = client.published;
    stream.listen((MqttPublishMessage? message) {
      final String? topicName = message?.variableHeader?.topicName;
      print(
          'EXAMPLE::Published notification:: topic is ${topicName}, with Qos ${message!.header!.qos}');
      // if (message?.payload.message.length! > 0) {
      for (String topic in subscribers.keys) {
        if (topic == topicName) {
          for (MQTTInstance instance in subscribers[topic]!) {
            instance.messageReceived(
                topicName.toString(),
                MqttPublishPayload.bytesToStringAsString(
                    message.payload.message));
          }
        }
      }
      // }
    });
  }

  // Future<dynamic> sendMessage(String topic, String message) async {
  //   try {
  //     final builder = MqttClientPayloadBuilder();
  //     builder.addString(message);

  //     /// Subscribe to it
  //     // print('EXAMPLE::Subscribing to the Dart/Mqtt_client/testtopic topic');
  //     // client.subscribe(topic, MqttQos.exactlyOnce);

  //     /// Publish it
  //     print('EXAMPLE::Publishing our topic');
  //     await client.publishMessage(topic, MqttQos.exactlyOnce, builder.payload);
  //     return true;
  //   } catch (error) {
  //     return false;
  //   }
  // }

  void subscribe(String topic, MQTTInstance instance) {
    List<MQTTInstance>? list = subscribers[topic];
    if (list == null) {
      list = [];
      list.add(instance);
      subscribers[topic] = list;
    } else {
      list.add(instance);
    }
  }
}

class MQTTInstance {
  void messageReceived(String topic, String message) {}
}
