#!/bin/bash

# DMG oluşturma script'i

APP_NAME="NaturalScrollingToggle"
APP_DIR="${APP_NAME}.app"
DMG_NAME="${APP_NAME}"
DMG_TEMP="temp_dmg"
VOLUME_NAME="Natural Scrolling Toggle"

echo "📦 DMG oluşturuluyor..."

# Önce uygulamayı derle
if [ ! -d "$APP_DIR" ]; then
    echo "Uygulama bulunamadı, önce derleniyor..."
    ./build.sh
fi

# Eski DMG ve temp klasörlerini temizle
rm -rf "${DMG_NAME}.dmg"
rm -rf "${DMG_TEMP}"
rm -rf "${DMG_TEMP}.dmg"

# Temp klasörü oluştur
mkdir -p "${DMG_TEMP}"

# Uygulamayı kopyala
cp -R "${APP_DIR}" "${DMG_TEMP}/"

# Applications klasörüne sembolik link oluştur (opsiyonel)
ln -s /Applications "${DMG_TEMP}/Applications"

# DMG oluştur
echo "DMG dosyası oluşturuluyor..."
hdiutil create -srcfolder "${DMG_TEMP}" -volname "${VOLUME_NAME}" -fs HFS+ -fsargs "-c c=64,a=16,e=16" -format UDRW -size 50m "${DMG_TEMP}.dmg"

# DMG'yi mount et
DEVICE=$(hdiutil attach -readwrite -noverify -noautoopen "${DMG_TEMP}.dmg" | egrep '^/dev/' | sed 1q | awk '{print $1}')
echo "DMG mount edildi: $DEVICE"

# Kısa bir süre bekle
sleep 2

# DMG'yi unmount et
hdiutil detach "${DEVICE}"

# DMG'yi sıkıştır ve final haline getir
echo "DMG sıkıştırılıyor..."
hdiutil convert "${DMG_TEMP}.dmg" -format UDZO -imagekey zlib-level=9 -o "${DMG_NAME}.dmg"

# Temp dosyaları temizle
rm -rf "${DMG_TEMP}"
rm -rf "${DMG_TEMP}.dmg"

echo "✅ DMG başarıyla oluşturuldu: ${DMG_NAME}.dmg"
