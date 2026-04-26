# Configurazione Android per NFC

Dopo aver eseguito `flutter create cosola_totem_test --org it.cosola`, aggiungere queste righe al file:

`android/app/src/main/AndroidManifest.xml`

## Permessi (dentro al tag <manifest>, prima di <application>)

```xml
<uses-permission android:name="android.permission.NFC" />
<uses-feature android:name="android.hardware.nfc" android:required="true" />
```

## Esempio completo della parte iniziale di AndroidManifest.xml

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <!-- NFC -->
    <uses-permission android:name="android.permission.NFC" />
    <uses-feature android:name="android.hardware.nfc" android:required="true" />

    <!-- Internet (per Firebase in Sprint 4) -->
    <uses-permission android:name="android.permission.INTERNET" />

    <application
        android:label="Cosola Totem"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:taskAffinity=""
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <!-- ... resto del file invariato ... -->
        </activity>
    </application>
</manifest>
```

## minSdkVersion

Verificare in `android/app/build.gradle` che ci sia:
```
minSdkVersion 21
```
(NFC richiede almeno Android 5.0, ma il Tab S7 ha Android 11+ quindi va benissimo)
