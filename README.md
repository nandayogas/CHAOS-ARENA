# CHAOS ARENA

Game 3D action arena, dibuat dengan Godot 4, target Android.

## Struktur

- `scenes/` scene Godot (.tscn)
- `scripts/` script GDScript (.gd)
- `assets/` asset 3D, texture, HDRI, dan audio. **Tidak ada di GitHub.**

## Memasang asset di HP

Asset disimpan di `/sdcard/Download/CHAOS_ARENA_ASSETS` dan disalin ke folder proyek:

```
mkdir -p ~/chaos-arena/assets
cp -r /sdcard/Download/CHAOS_ARENA_ASSETS/* ~/chaos-arena/assets/
```

Setelah itu buka proyek di Godot. Godot akan mengimpor asset secara otomatis.

## Alur kerja

1. Kerjakan kode dan scene.
2. Commit dan push ke GitHub.
3. Di perangkat lain, clone repositori, lalu salin asset dari backup.
