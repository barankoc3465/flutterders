import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

@pragma('vm:entry-point')
Future<void> interactiveCallback(Uri? data) async {
  if (data?.host == 'increment') {
    final currentValue = await HomeWidget.getWidgetData<int>('counter', defaultValue: 0);
    final nextValue = (currentValue ?? 0) + 1;

    await HomeWidget.saveWidgetData<int>('counter', nextValue);

    if (Platform.isAndroid) {
      await HomeWidget.updateWidget(
        qualifiedAndroidName: 'com.example.flutterders.CounterWidgetReceiver',
      );
    }
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  HomeWidget.registerInteractivityCallback(interactiveCallback).catchError((_) {});
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Home Widget Counter',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(title: 'Home Widget Counter'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  @override
  void initState() {
    super.initState();
    _loadCounter();
  }

  Future<void> _loadCounter() async {
    try {
      final storedValue = await HomeWidget.getWidgetData<int>('counter', defaultValue: 0);
      if (!mounted) return;
      setState(() {
        _counter = storedValue ?? 0;
      });
    } on Object catch (exception) {
      debugPrint('Failed to load counter from widget data: $exception');
    }
  }

  Future<void> _persistCounter(int nextValue) async {
    if (!mounted) return;
    setState(() {
      _counter = nextValue;
    });

    try {
      await HomeWidget.saveWidgetData<int>('counter', nextValue);
      if (Platform.isAndroid) {
        await HomeWidget.updateWidget(
          qualifiedAndroidName: 'com.example.flutterders.CounterWidgetReceiver',
        );
      }
    } on Object catch (exception) {
      debugPrint('Failed to persist counter: $exception');
    }
  }

  Future<void> _incrementCounter() async {
    await _persistCounter(_counter + 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
