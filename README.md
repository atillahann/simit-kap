# Simit Kap, Android

Oyunun kendisi: `app/src/main/assets/index.html`. Her degisiklikte GitHub paketi kendisi uretir:
Actions > Android paketi > en ustteki calisma > `simit-kap`. Icindeki APK telefonda denemek icindir.

Magaza paketi (AAB) icin depoya iki gizli deger eklenir: `IMZA_BASE64` ve `IMZA_SIFRESI`. Imza dosyasi asla depoya konmaz.

Bu surumde reklam kapali (`CFG.ads:false`) ve siralama yalniz telefonda tutulur.

## iPhone

`ios/` klasoru ayni oyun dosyasini kullanir, Mac'e gerek yoktur: bulutta derlenir ve sanal iPhone'da denenir (Actions > iPhone paketi).
Gercek telefon ve App Store icin Apple Developer hesabi gerekir. Siralama Game Center'dadir: `simitkap.haftalik`, `simitkap.aylik`.
