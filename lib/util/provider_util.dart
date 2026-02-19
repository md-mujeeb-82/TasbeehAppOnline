// ignore_for_file: import_of_legacy_library_into_null_safe

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasbeeh/providers/data.dart';

class ProviderUtil {
  static Future<bool> loadAllProviders(BuildContext context) async {
    final auth = Provider.of<Data>(context, listen: false);

    // while (!auth.isConnected()) {
    //   // Do Nothing
    // }
    return true;
  }
}
