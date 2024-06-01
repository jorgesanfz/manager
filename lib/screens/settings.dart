import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:manager/utils/strings.dart';

import '../widgets/forms/create_worker.dart';

class SettingsScreen extends StatelessWidget {
  SettingsScreen({super.key});

  final strings = Strings();
  final List cardStyle = [
    RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(5),
    ),
    const EdgeInsets.symmetric(vertical: 10, horizontal: 50),
  ];

  @override
  Widget build(BuildContext context) {
    final lang = strings.currentLang;
    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text(strings.getTitleString('settings'))),
      ),
      body: Container(
        margin: const EdgeInsets.all(50),
        child: ListView(
          children: [
            Card(
              margin: cardStyle[1] as EdgeInsetsGeometry,
              shape: cardStyle[0] as RoundedRectangleBorder,
              child: ListTile(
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
            ),
            Card(
              margin: cardStyle[1] as EdgeInsetsGeometry,
              shape: cardStyle[0] as RoundedRectangleBorder,
              child: ListTile(
                shape: cardStyle.first,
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
            ),
            Card(
              margin: cardStyle[1] as EdgeInsetsGeometry,
              shape: cardStyle[0] as RoundedRectangleBorder,
              child: ListTile(
                shape: cardStyle.first,
                title: Text(strings.getLangString('notifications', lang)),
                trailing: const CupertinoSwitch(
                  value: false,
                  onChanged: null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
