//
//  LayoutConverter.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Переводит текст, набранный не в той раскладке: `ghbdtn. rfr ltkf?` → `привет. как дела?`.
///
/// Текст режется на слова по пробелам. Знаки препинания по краям слова неоднозначны:
/// клавиши `. , ; ' [ ]` в русской раскладке — это буквы `ю б ж э х ъ`.
/// Край переводится в буквы, только если слово с ними есть в словаре, а без них — нет.
/// Иначе знаки остаются как набраны.
struct LayoutConverter {
    /// Таблицы пары раскладок.
    let mapping: LayoutPairMapping
    /// Словарь для разрешения неоднозначных краёв слова.
    let wordValidator: any WordValidator

    /// Переводит текст. `nil`, если переводить нечего.
    func convert(_ text: String) -> LayoutConversion? {
        guard let direction = mapping.direction(for: text) else {
            return nil
        }
        let characterMap = mapping.characterMap(for: direction)
        let targetLayout = mapping.pair.target(of: direction)

        let convertedText = TextSegment.split(text)
            .map { segment in
                convert(segment, using: characterMap, languageCode: targetLayout.languageCode)
            }
            .joined()

        return LayoutConversion(text: convertedText, targetLayout: targetLayout)
    }

    /// Переводит один кусок текста: пробелы не трогает, слово переводит с учётом краёв.
    private func convert(
        _ segment: TextSegment,
        using characterMap: CharacterMap,
        languageCode: String?
    ) -> String {
        switch segment {
        case .whitespace(let spaces):
            spaces
        case .word(let word):
            convert(EdgedWord(word), using: characterMap, languageCode: languageCode)
        }
    }

    /// Выбирает между «края — буквы» и «края — знаки препинания».
    private func convert(
        _ word: EdgedWord,
        using characterMap: CharacterMap,
        languageCode: String?
    ) -> String {
        let fullyConverted = characterMap.convert(word.whole)
        guard word.hasEdges else {
            return fullyConverted
        }
        guard !word.core.isEmpty else {
            return word.whole
        }

        let convertedCore = characterMap.convert(word.core)
        let withOriginalEdges = word.leading + convertedCore + word.trailing

        let edgesBecomeLetters = characterMap.convert(word.leading + word.trailing).contains(where: \.isLetter)
        guard edgesBecomeLetters else {
            return withOriginalEdges
        }

        let lettersWord = fullyConverted.trimmingNonLetterEdges()
        let isLettersWordValid = wordValidator.isValidWord(lettersWord, languageCode: languageCode)
        let isCoreWordValid = wordValidator.isValidWord(convertedCore, languageCode: languageCode)

        return isLettersWordValid && !isCoreWordValid ? fullyConverted : withOriginalEdges
    }
}

/// Кусок текста: слово или пробелы между словами.
private enum TextSegment {
    /// Подряд идущие непробельные символы.
    case word(String)
    /// Подряд идущие пробелы, табы и переводы строк.
    case whitespace(String)

    /// Режет текст на слова и пробелы, сохраняя порядок.
    static func split(_ text: String) -> [TextSegment] {
        var segments: [TextSegment] = []
        var current = ""
        var isCurrentWhitespace = false

        for character in text {
            if !current.isEmpty, character.isWhitespace != isCurrentWhitespace {
                segments.append(make(current, isWhitespace: isCurrentWhitespace))
                current = ""
            }
            current.append(character)
            isCurrentWhitespace = character.isWhitespace
        }
        if !current.isEmpty {
            segments.append(make(current, isWhitespace: isCurrentWhitespace))
        }
        return segments
    }

    /// Создаёт кусок нужного вида.
    private static func make(_ text: String, isWhitespace: Bool) -> TextSegment {
        isWhitespace ? .whitespace(text) : .word(text)
    }
}

/// Слово, разобранное на знаки препинания слева, середину и знаки справа.
private struct EdgedWord {
    /// Слово целиком.
    let whole: String
    /// Знаки препинания в начале.
    let leading: String
    /// Середина слова.
    let core: String
    /// Знаки препинания в конце.
    let trailing: String

    /// Есть ли знаки препинания хотя бы с одного края.
    var hasEdges: Bool {
        !leading.isEmpty || !trailing.isEmpty
    }

    /// Разбирает слово. Краем считаются символы, не являющиеся буквами или цифрами.
    init(_ word: String) {
        whole = word
        let leadingPart = word.prefix(while: Self.isPunctuation)
        let rest = word.dropFirst(leadingPart.count)
        let trailingCount = rest.reversed().prefix(while: Self.isPunctuation).count

        leading = String(leadingPart)
        core = String(rest.dropLast(trailingCount))
        trailing = String(rest.suffix(trailingCount))
    }

    /// Знак препинания или символ — не буква и не цифра.
    private static func isPunctuation(_ character: Character) -> Bool {
        !character.isLetter && !character.isNumber
    }
}

private extension String {
    /// Строка без небуквенных символов по краям: `«привет»,` → `привет`.
    func trimmingNonLetterEdges() -> String {
        let withoutLeading = drop { !$0.isLetter }
        let trailingCount = withoutLeading.reversed().prefix { !$0.isLetter }.count
        return String(withoutLeading.dropLast(trailingCount))
    }
}
