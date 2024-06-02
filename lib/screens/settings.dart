import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../widgets/forms/create_client.dart';
import '/utils/strings.dart';
import '/widgets/forms/create_worker.dart';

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
                title: Text(strings.getLangTitle('createWorker')),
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
                title: Text(strings.getLangTitle('createClient')),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CreateClientScreen(),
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
                title: const Text('Notifications'),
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
