// ignore_for_file: use_key_in_widget_constructors, constant_identifier_names, library_private_types_in_public_api, use_build_context_synchronously, import_of_legacy_library_into_null_safe

import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasbeeh/util/function_util.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/app_drawer.dart';
import '../util/provider_util.dart';
import '../providers/data.dart';

class HomePage extends StatefulWidget {
  static const ROUTE_NAME = '/home-page';

  @override
  _HomePageState createState() => _HomePageState();

  static Future<dynamic> onMessage(Map<String, dynamic> data) async {
    return true;
  }
}

class _HomePageState extends State<HomePage> {
  bool _isLoading = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();

    Data data = Provider.of<Data>(context, listen: false);

    Timer.run(() {
      timer = Timer.periodic(const Duration(seconds: 1), (timer) async {
        if (data.data['dirty'] == true) {
          setState(() {});
          data.data['dirty'] = false;
        }
      });
    });
  }

  @override
  void dispose() {
    final timer1 = timer;
    if (timer1 != null) {
      timer1.cancel();
    }
    super.dispose();
  }

  Future<void> _refreshPageState() async {
    Data data = Provider.of<Data>(context, listen: false);

    setState(() {
      _isLoading = true;
    });
    try {
      bool result = await ProviderUtil.loadAllProviders(context);
      if (result == false) {
        FunctionUtil.showErrorSnackBar(context);
      }
    } catch (error) {
      FunctionUtil.showErrorSnackBar(context);
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Data data = Provider.of<Data>(context);

    ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Smart Tasbeeh',
          style: TextStyle(
              fontSize: (Platform.isAndroid
                      ? (MediaQuery.of(context).size.width >= 380 ? 19 : 15)
                      : 15) /
                  MediaQuery.of(context).textScaleFactor),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              setState(() {
                _isLoading = true;
              });
              await ProviderUtil.loadAllProviders(context);
              setState(() {
                _isLoading = false;
              });
            },
            icon: Icon(
              Icons.refresh,
              size: Platform.isAndroid
                  ? (MediaQuery.of(context).size.width >= 380 ? null : 15)
                  : 15 / MediaQuery.of(context).textScaleFactor,
            ),
            label: Text(
              'Refresh',
              style: TextStyle(
                  fontSize: Platform.isAndroid
                      ? (MediaQuery.of(context).size.width >= 380 ? null : 10)
                      : 10 / MediaQuery.of(context).textScaleFactor),
            ),
            style: TextButton.styleFrom(
                textStyle: TextStyle(
              color: Colors.green[800],
            )),
          ),
        ],
      ),
      drawer: Drawer(
        child: MainDrawer(),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Container(
                height: MediaQuery.of(context).size.height - 135,
                child: Container(
                  height: 200,
                  margin: const EdgeInsets.all(15),
                  width: double.infinity,
                  child: Column(children: [
                    Card(
                      elevation: 6,
                      child: Container(
                        height: MediaQuery.of(context).size.height / 3,
                        width: MediaQuery.of(context).size.width / 1.1,
                        padding: const EdgeInsets.fromLTRB(5, 20, 5, 15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                Text(
                                  data.targetCount.toString(),
                                  // "88888",
                                  style: TextStyle(
                                      color: Colors.green[800],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 50 /
                                          MediaQuery.of(context)
                                              .textScaleFactor),
                                ),
                                SizedBox(
                                    height: MediaQuery.of(context).size.height /
                                        80),
                                Text('Target',
                                    style: TextStyle(
                                        fontSize: 16 /
                                            MediaQuery.of(context)
                                                .textScaleFactor,
                                        fontWeight: FontWeight.bold)),
                                SizedBox(
                                    height: MediaQuery.of(context).size.height /
                                        35),
                                Text(
                                  data.totalCount.toString(),
                                  // "88888",
                                  style: TextStyle(
                                      color: Colors.green[800],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 50 /
                                          MediaQuery.of(context)
                                              .textScaleFactor),
                                ),
                                SizedBox(
                                    height: MediaQuery.of(context).size.height /
                                        80),
                                Text('Total',
                                    style: TextStyle(
                                        fontSize: 16 /
                                            MediaQuery.of(context)
                                                .textScaleFactor,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Column(
                              children: [
                                Text(
                                  data.count.toString(),
                                  // "88888",
                                  style: TextStyle(
                                      color: Colors.green[800],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 50 /
                                          MediaQuery.of(context)
                                              .textScaleFactor),
                                ),
                                SizedBox(
                                    height: MediaQuery.of(context).size.height /
                                        80),
                                Text('Current',
                                    style: TextStyle(
                                        fontSize: 16 /
                                            MediaQuery.of(context)
                                                .textScaleFactor,
                                        fontWeight: FontWeight.bold)),
                                SizedBox(
                                    height: MediaQuery.of(context).size.height /
                                        35),
                                Text(
                                  data.dayCount.toString(),
                                  // "88888",
                                  style: TextStyle(
                                      color: Colors.green[800],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 50 /
                                          MediaQuery.of(context)
                                              .textScaleFactor),
                                ),
                                SizedBox(
                                    height: MediaQuery.of(context).size.height /
                                        80),
                                Text('Today',
                                    style: TextStyle(
                                        fontSize: 16 /
                                            MediaQuery.of(context)
                                                .textScaleFactor,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height / 100),
                    Card(
                      elevation: 6,
                      child: Hero(
                        tag: 'about-water',
                        child: Card(
                          elevation: 6,
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: InkWell(
                              child: Image.asset('assets/images/logo.png'),
                              onTap: () {
                                try {
                                  launchUrl(
                                      Uri.https('alithistech.com', '/', {}));
                                } catch (error) {
                                  FunctionUtil.showErrorSnackBar(context);
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
    );
  }
}
