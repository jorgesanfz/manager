import 'package:flutter/material.dart';
import 'package:manager/screens/services.dart';
import 'package:manager/screens/settings.dart';
import 'package:manager/screens/workers.dart';
import 'package:manager/utils/strings.dart';
import 'package:manager/widgets/calendars/daily_calendar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

final screens = [
  {
    'title': 'workers',
    'icon': Icons.people,
    'widget': WorkerScreen(),
    'image': 'card.png'
  },
  {
    'title': 'services',
    'icon': Icons.shopping_cart,
    'widget': ServicesScreen(),
    'image': 'card_2.png'
  },
  {
    'title': 'settings',
    'icon': Icons.settings,
    'widget': SettingsScreen(),
    'image': 'card_alt.png'
  },
];

class _HomeScreenState extends State<HomeScreen> {
  final strings = Strings();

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
            child: SingleChildScrollView(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Wrap(
                    direction: Axis.vertical,
                    spacing: 20,
                    alignment: WrapAlignment.center,
                    children: screens.map((screen) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    screen['widget'] as Widget),
                          );
                        },
                        child: Card(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                          child: Container(
                            padding: const EdgeInsets.only(left: 24),
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage(
                                    'assets/images/${screen['image']}'),
                                fit: BoxFit.cover,
                                opacity: 0.8,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            width: constraints.maxWidth / 4,
                            // width of each item
                            height: constraints.maxHeight / 3.5,
                            // height of each item
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 20),
                                  Text(
                                    strings.getTitleString(
                                        screen['title'] as String),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .secondary,
                                            fontWeight: FontWeight.bold),
                                  ),
                                  Icon(
                                    screen['icon'] as IconData,
                                    color:
                                        Theme.of(context).colorScheme.tertiary,
                                    size: 80,
                                  ),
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
                      child: const DayCalendar())
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
