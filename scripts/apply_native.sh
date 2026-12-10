#!/usr/bin/env bash
# Instala en android/ : lector de notificaciones, receptor de "Compartir" y reglas R8 (idempotente).
set -e
cd "$(dirname "$0")/.."
M=android/app/src/main/AndroidManifest.xml
[ -f "$M" ] || { echo "No existe android/. Corre scripts/setup.sh primero."; exit 0; }
D=android/app/src/main/java/com/yapetracker/notif
mkdir -p "$D" && cp native/android/*.java "$D/"
cp native/android/proguard-rules.pro android/app/proguard-rules.pro
cp -r native/android/res/. android/app/src/main/res/
python3 - <<'PY'
import re, glob
p='android/app/src/main/AndroidManifest.xml'
s=open(p,encoding='utf-8').read()
for key, snip in (('YapeNotificationService','service_snippet.xml'),('ShareReceiverActivity','share_snippet.xml')):
    if key not in s:
        sn=open('native/android/'+snip,encoding='utf-8').read()
        s=s.replace('</application>', sn+'\n    </application>',1)
s=re.sub(r'(<application[^>]*?android:label=")[^"]*(")', r'\1TrackerGest\2', s, count=1)
open(p,'w',encoding='utf-8').write(s)
for g in glob.glob('android/app/build.gradle*'):
    t=open(g,encoding='utf-8').read()
    if 'proguard-android.txt' in t:
        t=t.replace('proguard-android.txt','proguard-android-optimize.txt'); open(g,'w',encoding='utf-8').write(t)
    if 'proguard-rules.pro' in t: continue
    line=('proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")' if g.endswith('.kts')
          else "proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'")
    t2=re.sub(r'(?m)^([ \t]*)(signingConfig[ \t=].*)$', lambda m: m.group(0)+'\n'+m.group(1)+line, t, count=1)
    open(g,'w',encoding='utf-8').write(t2)
PY
echo "Nativo instalado: notificaciones de Yape + Compartir + icono + nombre TrackerGest + reglas R8."
