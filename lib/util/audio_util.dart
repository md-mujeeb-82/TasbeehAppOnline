// ignore_for_file: import_of_legacy_library_into_null_safe

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class AudioUtil {
  final AudioPlayer audioPlayer = AudioPlayer();
  Uint8List tickData = Uint8List(1);
  Uint8List complete100Data = Uint8List(1);
  Uint8List completedFullData = Uint8List(1);

  void loadAudio() async {
    ByteData bytes = await rootBundle.load('assets/audio/Illalllah.mp3');
    tickData =
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);

    bytes = await rootBundle.load('assets/audio/Wahdahu.mp3');
    complete100Data =
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);

    bytes = await rootBundle.load('assets/audio/Qadeer.mp3');
    completedFullData =
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);

    audioPlayer.setReleaseMode(ReleaseMode.STOP);
  }

  void playTickAudio() {
    audioPlayer.playBytes(tickData);
  }

  void play100CompleteAudio() {
    audioPlayer.playBytes(complete100Data);
  }

  void playTasbeehCompleteAudio() {
    audioPlayer.playBytes(completedFullData);
  }
}
