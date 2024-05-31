import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../views/create_worker.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          title: Text('Create Worker'),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CreateWorkerScreen(),
              ),
            );
          },
        ),
        ListTile(
          title: Text('Notifications'),
          trailing: CupertinoSwitch(
            value: false,
            onChanged: null,
          ),
        ),
      ],
    );
  }
}
