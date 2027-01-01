#!/bin/bash
# Sanal telefonda uygulamayi acar, Oyna'ya basar, turun bittigini gunlukten dogrular.
kur() { adb logcat -d | grep -o "SIMITKAP [^\"]*" ; }
adb install -r "$(find paket -name '*.apk' | head -1)" || exit 1
adb logcat -c
adb shell am start -W -n com.appdeposu.simitkap/.MainActivity
for i in $(seq 1 30); do kur | grep -q hazir && break; sleep 2; done
sleep 2; adb exec-out screencap -p > ekran-1.png
b=$(adb shell wm size | grep -oE '[0-9]+x[0-9]+' | tail -1); W=${b%x*}; H=${b#*x}
for y in 78 81 84 87; do adb shell input tap $((W/2)) $((H*y/100)); sleep 1; done
for i in $(seq 1 15); do kur | grep -q "tur bitti" && break; adb shell input tap $((W/2)) $((H*50/100)); sleep 2; done
sleep 2; adb exec-out screencap -p > ekran-2.png
kur
adb logcat -d | grep -E "FATAL EXCEPTION|AndroidRuntime: " | head
kur | grep -q "tur bitti" && ! kur | grep -q HATA
