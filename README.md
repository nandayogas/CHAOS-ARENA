# CHAOS ARENA

Game 3D action arena, Godot 4, target Android (portrait 720x1280).

## Alur game

Menu utama -> Pilih karakter -> Pilih arena -> Arena (wave 1-4, lalu boss) -> Menang / Kalah -> Menu.

Arena 2 terbuka setelah Arena 1 dimenangkan. Koin dan progres disimpan di `user://save.json`.

## Struktur

- `scenes/` scene Godot (.tscn): menu, pilih karakter, pilih arena, arena, pemain, musuh, boss
- `scripts/arena.gd` susunan arena, HUD, panel pause, pengaturan, victory, dekorasi, bar HP musuh
- `scripts/save_data.gd` autoload untuk koin, arena terbuka, dan pengaturan
- `scripts/gameplay/` pemain, kamera, HP, combat, musuh, boss, wave manager
- `scripts/ui/` menu, pilih karakter, pilih arena, joystick, pause, pengaturan, victory
- `scripts/anim_driver.gd` memutar Idle, Walk, dan aksi sekali pakai
- `assets/` asset 3D, HDRI, dan audio. **Tidak ada di GitHub.**

## Asset

Semua model, texture, dan HDRI diambil dari `CHAOS_ARENA_ASSETS` dan disalin ke `assets/`. Cara menyalin:

```
mkdir -p assets
cp -r /sdcard/Download/CHAOS_ARENA_ASSETS/* assets/
```

Di dalam kode, semua path asset memakai awalan `res://assets/`.

## Kontrol

- Android: joystick kiri, geser layar di kanan untuk memutar kamera, tombol SERANG, SKILL, ULTI, DODGE, LOMPAT, dan JEDA.
- Keyboard (untuk tes di PC): WASD, Space untuk lompat.

## Catatan

- Partikel pukulan dibuat dari kode Godot, bukan dari asset.
- Bar HP musuh adalah UI yang diproyeksikan dari posisi 3D.
- Navigasi musuh memakai satu bidang datar, sehingga musuh bisa tersangkut di dinding atau batu.
