# Natural Scrolling Toggle

macOS menü çubuğunda (top bar) çalışan, mouse'un Natural Scrolling özelliğini açıp kapatabilen basit bir uygulama.

## Özellikler

- Menü çubuğunda ikon gösterir
- System Settings'i açma seçeneği
- Natural Scrolling'ı açıp kapatma (switch görünümü)
- Mevcut durumu gösterir

![Screenshot 1](./image1.png)

![Screenshot 2](./image2.png)

## Kurulum

1. Terminal'de proje klasörüne gidin:
```bash
cd "toggle-natural-scrolling"
```

2. Build script'ini çalıştırılabilir yapın:
```bash
chmod +x build.sh
```

3. Uygulamayı derleyin:
```bash
./build.sh
```

4. Uygulamayı çalıştırın:
```bash
open NaturalScrollingToggle.app
```

## DMG Oluşturma

Dağıtım için DMG dosyası oluşturmak için:

```bash
./create_dmg.sh
```

Bu komut `NaturalScrollingToggle.dmg` dosyasını oluşturur. Bu DMG dosyasını başkalarıyla paylaşabilirsiniz.

## Kullanım

- Menü çubuğundaki 🖱️ ikonuna tıklayın
- **"System Settings'i Aç"** seçeneği ile System Settings'teki Mouse sayfasını açabilirsiniz
- **"Natural Scrolling: On/Off"** seçeneği ile doğrudan açıp kapatabilirsiniz
- İkonun yanında ✓ işareti görünüyorsa Natural Scrolling açıktır

## Notlar

- Uygulama menü çubuğunda çalışır (Dock'ta görünmez)
- Çıkış yapmak için menüden "Çıkış" seçeneğini kullanın veya ⌘Q tuşlarına basın
- İlk çalıştırmada macOS güvenlik izni isteyebilir
