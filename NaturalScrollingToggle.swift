import Cocoa
import AppKit
import CoreFoundation
import Foundation

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusBarItem: NSStatusItem?
    var menu: NSMenu?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Menü bar'da ikon oluştur
        statusBarItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusBarItem?.button {
            button.title = "🖱️"
            button.action = nil  // Buton tıklaması menüyü açsın
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
        
        // Menü oluştur
        menu = NSMenu()
        
        // 1. Seçenek: System Settings'i aç
        let openSettingsItem = NSMenuItem(title: "System Settings'i Aç", action: #selector(openSystemSettings), keyEquivalent: "")
        openSettingsItem.target = self
        menu?.addItem(openSettingsItem)
        menu?.addItem(NSMenuItem.separator())
        
        // 2. Seçenek: Natural Scrolling toggle (switch görünümü)
        let toggleItem = NSMenuItem(title: "", action: #selector(toggleNaturalScrolling), keyEquivalent: "")
        toggleItem.target = self
        toggleItem.tag = 100  // Tag ile kolayca bulmak için
        menu?.addItem(toggleItem)
        menu?.addItem(NSMenuItem.separator())
        menu?.addItem(NSMenuItem(title: "Çıkış", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        
        statusBarItem?.menu = menu
        
        // İlk durumu güncelle
        updateMenuTitle()
    }
    
    @objc func toggleNaturalScrolling() {
        let currentState = isNaturalScrollingEnabled()
        let newState = !currentState
        
        // Natural Scrolling ayarını değiştir - defaults komutu ile
        let defaultsProcess = Process()
        defaultsProcess.launchPath = "/usr/bin/defaults"
        defaultsProcess.arguments = ["write", "-g", "com.apple.swipescrolldirection", "-bool", newState ? "true" : "false"]
        defaultsProcess.launch()
        defaultsProcess.waitUntilExit()
        
        // Core Foundation ile ayarı senkronize et
        if let key = "com.apple.swipescrolldirection" as CFString? {
            let value = newState ? kCFBooleanTrue : kCFBooleanFalse
            CFPreferencesSetValue(key, value, kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
            CFPreferencesSynchronize(kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        }
        
        // Ayarın uygulanması için CFPreferences daemon'ı yeniden başlat
        let syncProcess = Process()
        syncProcess.launchPath = "/usr/bin/killall"
        syncProcess.arguments = ["cfprefsd"]
        syncProcess.launch()
        syncProcess.waitUntilExit()
        
        // Distributed notification gönder (System Settings'in güncellenmesi için)
        let notificationCenter = DistributedNotificationCenter.default()
        notificationCenter.post(name: NSNotification.Name("com.apple.Mouse.scrollwheel.scaling"), object: nil)
        notificationCenter.post(name: NSNotification.Name("com.apple.swipescrolldirection"), object: nil)
        
        // System Settings'i yenilemek için (sadece açıksa)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.refreshSystemSettings()
        }
        
        // Menüyü güncelle
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.updateMenuTitle()
        }
    }
    
    func isNaturalScrollingEnabled() -> Bool {
        let process = Process()
        process.launchPath = "/usr/bin/defaults"
        process.arguments = ["read", "-g", "com.apple.swipescrolldirection"]
        
        let pipe = Pipe()
        process.standardOutput = pipe
        process.launch()
        process.waitUntilExit()
        
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        if let output = String(data: data, encoding: .utf8) {
            let trimmed = output.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed == "1" || trimmed.lowercased() == "true"
        }
        
        // Varsayılan olarak false döndür (Natural Scrolling kapalı)
        return false
    }
    
    func refreshSystemSettings() {
        // System Settings'i yenilemek için killall kullan (daha güvenilir)
        // Yeni macOS (Ventura+) için System Settings
        let systemSettingsProcess = Process()
        systemSettingsProcess.launchPath = "/usr/bin/killall"
        systemSettingsProcess.arguments = ["System Settings"]
        systemSettingsProcess.launch()
        systemSettingsProcess.waitUntilExit()
        
        // Eski macOS için System Preferences (fallback)
        let systemPrefsProcess = Process()
        systemPrefsProcess.launchPath = "/usr/bin/killall"
        systemPrefsProcess.arguments = ["System Preferences"]
        systemPrefsProcess.launch()
        systemPrefsProcess.waitUntilExit()
    }
    
    @objc func openSystemSettings() {
        // macOS Ventura+ için System Settings'i aç ve Mouse sayfasına git
        let appleScript = """
        if application "System Settings" is running then
            tell application "System Settings"
                activate
                reveal anchor "Mouse" of pane id "com.apple.Mouse-Settings.extension"
            end tell
        else
            tell application "System Settings"
                activate
                delay 0.5
                reveal anchor "Mouse" of pane id "com.apple.Mouse-Settings.extension"
            end tell
        end if
        """
        
        let process = Process()
        process.launchPath = "/usr/bin/osascript"
        process.arguments = ["-e", appleScript]
        process.launch()
        process.waitUntilExit()
    }
    
    func updateMenuTitle() {
        if let menu = menu {
            // Tag ile toggle öğesini bul
            if let toggleItem = menu.item(withTag: 100) {
                let state = isNaturalScrollingEnabled()
                // Yatay switch görünümü için On/Off göster
                toggleItem.title = "Natural Scrolling: \(state ? "On" : "Off")"
                toggleItem.state = state ? .on : .off
            }
        }
        
        // İkon güncellemesi
        if let button = statusBarItem?.button {
            let state = isNaturalScrollingEnabled()
            button.title = state ? "🖱️✓" : "🖱️"
        }
    }
}

// Ana uygulama
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
