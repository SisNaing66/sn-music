"""Add permissions and the background audio service to the generated manifest."""
import shutil
from pathlib import Path

p = Path("android/app/src/main/AndroidManifest.xml")
s = p.read_text()

perms = "".join(
    f'    <uses-permission android:name="android.permission.{n}"/>\n'
    for n in ["INTERNET", "WAKE_LOCK", "FOREGROUND_SERVICE",
              "FOREGROUND_SERVICE_MEDIA_PLAYBACK", "READ_MEDIA_AUDIO",
              "POST_NOTIFICATIONS"]
)
perms += ('    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" '
          'android:maxSdkVersion="32"/>\n')
perms += ('    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" '
          'android:maxSdkVersion="29"/>\n')
s = s.replace("    <application", perms + "    <application", 1)
s = s.replace("<application", '<application android:requestLegacyExternalStorage="true"', 1)
s = s.replace('android:name=".MainActivity"',
              'android:name="com.ryanheise.audioservice.AudioServiceActivity"')
service = """
        <service android:name="com.ryanheise.audioservice.AudioService"
            android:foregroundServiceType="mediaPlayback" android:exported="true">
            <intent-filter>
                <action android:name="android.media.browse.MediaBrowserService"/>
            </intent-filter>
        </service>
        <receiver android:name="com.ryanheise.audioservice.MediaButtonReceiver"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MEDIA_BUTTON"/>
            </intent-filter>
        </receiver>
    </application>"""
s = s.replace("\n    </application>", service, 1)
assert "AudioServiceActivity" in s and "MediaButtonReceiver" in s, "patch failed"
p.write_text(s)

keep = Path("android/app/src/main/res/raw/keep.xml")
keep.parent.mkdir(parents=True, exist_ok=True)
keep.write_text('<resources xmlns:tools="http://schemas.android.com/tools" '
                'tools:keep="@drawable/*,@mipmap/*"/>\n')

# launcher icon, notification icon and app name
shutil.copytree(Path(__file__).parent / "res", "android/app/src/main/res",
                dirs_exist_ok=True)
manifest = p.read_text()
assert 'android:label="sn_music"' in manifest, "label not found"
p.write_text(manifest.replace('android:label="sn_music"', 'android:label="SN Music"'))
