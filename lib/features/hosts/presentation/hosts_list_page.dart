import 'package:flutter/widgets.dart';

class HostsListPage extends StatelessWidget {
  const HostsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: Text('No hosts yet'),
      ),
    );
  }
}
