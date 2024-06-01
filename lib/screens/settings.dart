import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:manager/utils/strings.dart';

import '../views/create_worker.dart';

class SettingsScreen extends StatelessWidget {
  SettingsScreen({super.key});

  final strings = Strings();

  @override
  Widget build(BuildContext context) {
    final lang = strings.currentLang;
    return Scaffold(
      body: ListView(
        children: [
          ListTile(
            title: Text(strings.getLangString('createWorker', lang)),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateWorkerScreen(),
                ),
              );
            },
          ),
          ListTile(
            title: Text(strings.getLangString('createClient', lang)),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateWorkerScreen(),
                ),
              );
            },
          ),
          ListTile(
            title: Text(strings.getLangString('notifications', lang)),
            trailing: const CupertinoSwitch(
              value: false,
              onChanged: null,
            ),
          ),
        ],
      ),
    );
  }
}
