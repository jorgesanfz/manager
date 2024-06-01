import 'package:flutter/material.dart';
import 'package:manager/models/worker.dart';
import 'package:manager/screens/settings.dart';
import 'package:manager/screens/worker.dart';
import 'package:manager/utils/strings.dart';
import 'package:manager/widgets/daily_calendar.dart';

import '../widgets/weekly_calendar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final strings = Strings();

  final screens = [
    {'title': 'workers', 'icon': Icons.people, 'widget': WorkerScreen()},
    {
      'title': 'services',
      'icon': Icons.shopping_cart,
      'widget': Text('Productos')
    },
    {'title': 'settings', 'icon': Icons.settings, 'widget': SettingsScreen()},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return Container(
            padding: const EdgeInsets.all(0),
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Wrap(
                  direction: Axis.vertical,
                  spacing: 20,
                  // space between lines
                  alignment: WrapAlignment.center,
                  // center the items
                  children: screens.map((screen) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => screen['widget'] as Widget),
                        );
                      },
                      child: SizedBox(
                        width: constraints.maxWidth / 4,
                        // width of each item
                        height: constraints.maxHeight / 3.5,
                        // height of each item
                        child: Card(
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  screen['icon'] as IconData,
                                  color:
                                      Theme.of(context).colorScheme.tertiary,
                                  size: 80,
                                ),
                                const SizedBox(height: 20),
                                Text(
                                    strings.getTitleString(
                                        screen['title'] as String),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant),),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                    width: constraints.maxWidth / 3 * 2,
                    height: constraints.maxHeight,
                    child: DayCalendar())
              ],
            ),
          );
        },
      ),
    );
  }
}
