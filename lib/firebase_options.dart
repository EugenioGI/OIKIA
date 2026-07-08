import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return android;
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAXxPXAlHBRGmyoDsb8fjla9zuqof9IVLc',
    appId: '1:63670730711:android:31cb2833b7b1049e795592',
    messagingSenderId: '63670730711',
    projectId: 'proyecto-materia-f7614',
    storageBucket: 'proyecto-materia-f7614.appspot.com',
  );
}
