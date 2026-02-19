// ignore_for_file: prefer_interpolation_to_compose_strings, annotate_overrides, avoid_print, constant_identifier_names

import 'package:flutter/material.dart';
import 'package:tasbeeh/util/audio_util.dart';
import 'package:tasbeeh/util/mqtt_util.dart';

class Data with ChangeNotifier, MQTTInstance {
  static const TOPIC_CURRENT_COUNT = 'ahmads/tasbeeh/count';
  static const TOPIC_TARGET_COUNT = 'ahmads/tasbeeh/targetCount';
  static const TOPIC_DAY_COUNT = 'ahmads/tasbeeh/dayCount';
  static const TOPIC_TOTAL_COUNT = 'ahmads/tasbeeh/totalCount';

  final dynamic _data = {};
  MQTTUtil mqttUtil = MQTTUtil();
  AudioUtil audioUtil = AudioUtil();

  Data() {
    _data['count'] = 0;
    _data['targetCount'] = 0;
    _data['dayCount'] = 0;
    _data['totalCount'] = 0;
    _data['dirty'] = false;

    mqttUtil.subscribe(TOPIC_CURRENT_COUNT, this);
    mqttUtil.subscribe(TOPIC_TARGET_COUNT, this);
    mqttUtil.subscribe(TOPIC_DAY_COUNT, this);
    mqttUtil.subscribe(TOPIC_TOTAL_COUNT, this);
    audioUtil.loadAudio();
  }

  bool isConnected() {
    return mqttUtil.isConnected();
  }

  void messageReceived(String topic, String message) {
    print('Received message from topic \'' +
        topic +
        '\' Message: \'' +
        message +
        '\'');
    if (topic == TOPIC_CURRENT_COUNT) {
      int newValue = int.parse(message);
      if (newValue > _data['count'] &&
          newValue != targetCount &&
          newValue != 100) {
        audioUtil.playTickAudio();
      }
      _data['count'] = newValue;
    } else if (topic == TOPIC_TARGET_COUNT) {
      _data['targetCount'] = int.parse(message);
    } else if (topic == TOPIC_DAY_COUNT) {
      _data['dayCount'] = int.parse(message);
    } else if (topic == TOPIC_TOTAL_COUNT) {
      _data['totalCount'] = int.parse(message);
    }

    if (count != 0 && count == targetCount) {
      audioUtil.playTasbeehCompleteAudio();
    } else if (count == 100) {
      audioUtil.play100CompleteAudio();
    }

    _data['dirty'] = true;
    notifyListeners();
  }

  // Future<dynamic> updateAutoState(bool isAutoOn) async {
  //   final result =
  //       await util.sendMessage(topicAutoControl, isAutoOn ? '1' : '0');
  //   notifyListeners();
  //   return result;
  // }

  // Future<dynamic> updatePumpState(int pumpNumber, bool isPumpOn) async {
  //   bool result = false;
  //   switch (pumpNumber) {
  //     case 1:
  //       result =
  //           await util.sendMessage(topicPump1Control, isPumpOn ? '1' : '0');
  //       break;
  //     case 2:
  //       result =
  //           await util.sendMessage(topicPump2Control, isPumpOn ? '1' : '0');
  //       break;
  //     case 3:
  //       result =
  //           await util.sendMessage(topicPump3Control, isPumpOn ? '1' : '0');
  //       break;
  //   }
  //   notifyListeners();
  //   return result;
  // }

  dynamic get data {
    return _data;
  }

  int get count {
    return _data['count'];
  }

  int get targetCount {
    return _data['targetCount'];
  }

  int get dayCount {
    return _data['dayCount'];
  }

  int get totalCount {
    return _data['totalCount'];
  }
}
