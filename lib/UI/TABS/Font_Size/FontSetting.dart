import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../AProvider.dart';

class FontSizeSettings extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final fontSizeNotifier = Provider.of<FontSizeNotifier>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Font Size Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Adjust Font Size:',
              style: TextStyle(fontSize: fontSizeNotifier.fontSize),
            ),
            SizedBox(height: 20),
            Slider(
              value: fontSizeNotifier.fontSize,
              min: 10.0,
              max: 50.0,
              divisions: 40,
              label: fontSizeNotifier.fontSize.round().toString(),
              onChanged: (value) {
                fontSizeNotifier.setFontSize(value);
              },
            ),
          ],
        ),
      ),
    );
  }
}
