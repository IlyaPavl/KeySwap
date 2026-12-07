//
//  SystemKeyboardLayoutService.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Carbon.HIToolbox

/// Раскладки macOS через Text Input Sources и `UCKeyTranslate`.
struct SystemKeyboardLayoutService: KeyboardLayoutCatalog, InputSourceSelecting {
    /// Коды клавиш, печатающих символы: буквы, цифры и знаки основного блока.
    private static let printableKeyCodes: ClosedRange<UInt16> = 0...50
    /// Максимальная длина символа, которую возвращает `UCKeyTranslate`.
    private static let maxTranslatedLength = 4

    // MARK: - KeyboardLayoutCatalog

    func enabledLayouts() -> [KeyboardLayout] {
        enabledLayoutSources().compactMap(Self.makeLayout)
    }

    func characterTable(for layout: KeyboardLayout) -> KeyCharacterTable? {
        guard let source = enabledLayoutSources().first(where: { Self.identifier(of: $0) == layout.id }),
              let layoutData: Data = Self.property(of: source, key: kTISPropertyUnicodeKeyLayoutData) else {
            return nil
        }
        return Self.makeCharacterTable(from: layoutData)
    }

    // MARK: - InputSourceSelecting

    func currentLayoutID() -> String? {
        guard let source = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue() else {
            return nil
        }
        return Self.identifier(of: source)
    }

    func selectLayout(withID id: String) {
        guard let source = enabledLayoutSources().first(where: { Self.identifier(of: $0) == id }) else {
            return
        }
        TISSelectInputSource(source)
    }

    // MARK: - Input sources

    /// Включённые источники ввода типа «раскладка клавиатуры».
    private func enabledLayoutSources() -> [TISInputSource] {
        let filter = [kTISPropertyInputSourceType as String: kTISTypeKeyboardLayout as String] as CFDictionary
        guard let list = TISCreateInputSourceList(filter, false)?.takeRetainedValue() else {
            return []
        }
        let sources = list as? [TISInputSource] ?? []
        return sources.filter { source in
            let isSelectable: Bool = Self.property(of: source, key: kTISPropertyInputSourceIsSelectCapable) ?? false
            return isSelectable
        }
    }

    /// Модель раскладки из источника ввода.
    private static func makeLayout(from source: TISInputSource) -> KeyboardLayout? {
        guard let id = identifier(of: source) else {
            return nil
        }
        let name: String = property(of: source, key: kTISPropertyLocalizedName) ?? id
        let languages: [String] = property(of: source, key: kTISPropertyInputSourceLanguages) ?? []
        let isASCIICapable: Bool = property(of: source, key: kTISPropertyInputSourceIsASCIICapable) ?? false

        return KeyboardLayout(
            id: id,
            name: name,
            languageCode: languages.first,
            isASCIICapable: isASCIICapable
        )
    }

    /// Идентификатор источника ввода.
    private static func identifier(of source: TISInputSource) -> String? {
        property(of: source, key: kTISPropertyInputSourceID)
    }

    /// Свойство источника ввода, приведённое к Swift-типу.
    private static func property<Value>(of source: TISInputSource, key: CFString) -> Value? {
        guard let pointer = TISGetInputSourceProperty(source, key) else {
            return nil
        }
        return Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue() as? Value
    }

    // MARK: - Character table

    /// Символы на каждой клавише без модификаторов и с Shift.
    private static func makeCharacterTable(from layoutData: Data) -> KeyCharacterTable {
        let keyboardType = UInt32(LMGetKbdType())
        var characters: [KeyStroke: Character] = [:]

        layoutData.withUnsafeBytes { buffer in
            guard let layout = buffer.baseAddress?.assumingMemoryBound(to: UCKeyboardLayout.self) else {
                return
            }
            for keyCode in printableKeyCodes {
                for isShifted in [false, true] {
                    let stroke = KeyStroke(keyCode: keyCode, isShifted: isShifted)
                    characters[stroke] = translate(stroke, layout: layout, keyboardType: keyboardType)
                }
            }
        }
        return KeyCharacterTable(characters: characters)
    }

    /// Символ, который раскладка печатает при нажатии. `nil` для пустых и управляющих символов.
    private static func translate(
        _ stroke: KeyStroke,
        layout: UnsafePointer<UCKeyboardLayout>,
        keyboardType: UInt32
    ) -> Character? {
        let modifierState: UInt32 = stroke.isShifted ? UInt32(shiftKey >> 8) : 0
        var deadKeyState: UInt32 = 0
        var length = 0
        var buffer = [UniChar](repeating: 0, count: maxTranslatedLength)

        let status = UCKeyTranslate(
            layout,
            stroke.keyCode,
            UInt16(kUCKeyActionDown),
            modifierState,
            keyboardType,
            OptionBits(kUCKeyTranslateNoDeadKeysMask),
            &deadKeyState,
            maxTranslatedLength,
            &length,
            &buffer
        )
        guard status == noErr, length == 1 else {
            return nil
        }

        let character = Character(String(utf16CodeUnits: buffer, count: length))
        let isPrintable = !character.isWhitespace && !character.unicodeScalars.contains {
            $0.properties.generalCategory == .control
        }
        return isPrintable ? character : nil
    }
}
