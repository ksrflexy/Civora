# Civora · A city built from focus time

<p><img src="Civora-Cover.jpg" width="280" alt="Civora city before and after focusing"></p>

**Windows x64 • Godot 4.8 • Go • Preview 0.2**  
Every three minutes of focus time advances your 3D city. Switch between three themes, follow local day and night, and watch cars, pedestrians and boats move across your desktop.

## Download the app and videos

1. [Download all files](https://github.com/ksrflexy/Civora/archive/refs/heads/main.zip) and extract the entire archive.
2. Double-click **Assemble.cmd**. This offline step joins the numbered files in `parts` and checks the SHA-256 of the original Windows ZIP and both MP4s. It never runs the app.
3. Extract **Civora-0.2-Windows-x64.zip**, then launch **Civora.exe** from the extracted folder. Keep Desktop.exe and Civora.pck beside it.

Unsigned preview. Desktop embedding uses Explorer WorkerW and is experimental. The primary monitor is supported. See [Turkish instructions](BASLA.txt).

## Türkçe

[Projeyi indir](https://github.com/ksrflexy/Civora/archive/refs/heads/main.zip), tümünü çıkar ve **Assemble.cmd** dosyasını aç. Oluşan Windows ZIP’ini de çıkar. **Civora.exe** ile başlat. İngilizce tanıtım ve Türkçe hikâye videoları aynı klasöre oluşturulur.

## Media

- Civora-40s-EN.mp4 · English vertical trailer with [English captions](Civora-EN.srt)
- Civora-Story-TR.mp4 · Turkish 15-second teaser
- [Original file hashes](release.sha256)

## Build

Open project.godot in Godot 4.8. Export the Windows pack as Civora.pck next to the official Windows x64 release template renamed Civora.exe. Build desktop.go on Windows with Go 1.23 or later using `go build -ldflags "-H windowsgui" -o Desktop.exe desktop.go`. Test wallpaper mode from the exported folder only. The helper targets Explorer's WorkerW and may be incompatible with some Windows builds.
Godot engine licensing and third-party notices are available at https://godotengine.org/license/
