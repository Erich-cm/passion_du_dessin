import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the flutterfire configure command.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // TES VRAIES CLÉS WEB
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCpILn83Fv2OyMy5Vqbi8XhN70xexlGpXY',
    appId: '1:711199921551:web:610bde8e283183c03267fa',
    messagingSenderId: '711199921551',
    projectId: 'passion-du-dessin',
    authDomain: 'passion-du-dessin.firebaseapp.com',
    storageBucket: 'passion-du-dessin.firebasestorage.app',
  );

  // CLÉS ANDROID (On garde tes anciennes clés, ça marchera pour tester sur le web)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCpILn83Fv2OyMy5Vqbi8XhN70xexlGpXY', 
    appId: '1:711199921551:android:4a92386773cd48a73267fa',
    messagingSenderId: '711199921551',
    projectId: 'passion-du-dessin',
    storageBucket: 'passion-du-dessin.firebasestorage.app',
  );

  // Le reste (iOS, macOS, Windows) on laisse des valeurs par défaut
  // car tu ne testes pas dessus pour l'instant
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCpILn83Fv2OyMy5Vqbi8XhN70xexlGpXY',
    appId: '1:711199921551:ios:REMPLACER',
    messagingSenderId: '711199921551',
    projectId: 'passion-du-dessin',
    storageBucket: 'passion-du-dessin.firebasestorage.app',
    iosBundleId: 'com.example.passion_du_dessin',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCpILn83Fv2OyMy5Vqbi8XhN70xexlGpXY',
    appId: '1:711199921551:ios:REMPLACER',
    messagingSenderId: '711199921551',
    projectId: 'passion-du-dessin',
    storageBucket: 'passion-du-dessin.firebasestorage.app',
    iosBundleId: 'com.example.passion_du_dessin',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCpILn83Fv2OyMy5Vqbi8XhN70xexlGpXY',
    appId: '1:711199921551:web:610bde8e283183c03267fa',
    messagingSenderId: '711199921551',
    projectId: 'passion-du-dessin',
    authDomain: 'passion-du-dessin.firebaseapp.com',
    storageBucket: 'passion-du-dessin.firebasestorage.app',
  );
}