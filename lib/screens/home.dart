import 'package:flutter/material.dart';
import 'package:manager/screens/settings.dart';
import 'package:manager/screens/worker.dart';
import 'package:manager/utils/strings.dart';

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
      'title': 'events',
      'icon': Icons.calendar_today,
      'widget': Text('Calendario')
    },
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
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return Container(
              margin: const EdgeInsets.all(50),
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: Wrap(
                spacing: 50, // space between rows
                runSpacing: 50, // space between lines
                alignment: WrapAlignment.center, // center the items
                children: screens.map((screen) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => screen['widget'] as Widget),
                      );
                      /*Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) {
                          return Scaffold(
                            appBar: AppBar(
                              leading: IconButton(
                                icon: const Icon(Icons.arrow_back),
                                onPressed: () => Navigator.pop(context),
                              ),
                              //title: Text('Screen Title'),
                            ),
                            body: screen['widget'] as Widget,
                          );
                        }),
                      );*/
                    },
                    child: SizedBox(
                      width: constraints.maxWidth / 2 - 100,
                      // width of each item
                      height: constraints.maxHeight / 2 - 100,
                      // height of each item
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                screen['icon'] as IconData,
                                color: Theme.of(context).colorScheme.secondary,
                                size: 50,
                              ),
                              const SizedBox(height: 20),
                              Text(
                                strings.getTitleString(screen['title'] as String),
                                style: Theme.of(context).textTheme.headlineLarge,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
          );
        },
      ),
    );
  }
}