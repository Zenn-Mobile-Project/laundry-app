import 'package:flutter/material.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // TODO: Firebase.initializeApp() once google-services.json / GoogleService-Info.plist are added.
  runApp(const LaundryOnDemandApp());
}
