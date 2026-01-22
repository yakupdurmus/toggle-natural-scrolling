#!/bin/bash

# Build script for Natural Scrolling Toggle

APP_NAME="NaturalScrollingToggle"
APP_DIR="NaturalScrollingToggle.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

# Temizle
rm -rf "$APP_DIR"

# Dizinleri oluştur
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# Swift dosyasını derle
echo "Derleniyor..."
swiftc -o "$MACOS_DIR/$APP_NAME" NaturalScrollingToggle.swift

if [ $? -ne 0 ]; then
    echo "Derleme hatası!"
    exit 1
fi

# Info.plist'i kopyala
cp Info.plist "$CONTENTS_DIR/"

# Çalıştırılabilir yap
chmod +x "$MACOS_DIR/$APP_NAME"

echo "✅ Uygulama başarıyla oluşturuldu: $APP_DIR"
echo "Uygulamayı çalıştırmak için: open $APP_DIR"
