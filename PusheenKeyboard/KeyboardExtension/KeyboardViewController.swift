import UIKit

final class KeyboardViewController: UIInputViewController {
    private let ink = UIColor(red: 0.30, green: 0.19, blue: 0.24, alpha: 1)
    private let keyPink = UIColor(red: 1.00, green: 0.91, blue: 0.95, alpha: 1)
    private let accentPink = UIColor(red: 1.00, green: 0.72, blue: 0.83, alpha: 1)
    private let backgroundPink = UIColor(red: 1.00, green: 0.82, blue: 0.89, alpha: 1)

    private var languageIsEnglish = false
    private var uppercase = true
    private var numbersMode = false
    private var rootStack: UIStackView!

    private let russianRows = ["йцукенгшщзх", "фывапролджэ", "ячсмитьбю"]
    private let englishRows = ["qwertyuiop", "asdfghjkl", "zxcvbnm"]
    private let numberRows = ["1234567890", "@#$%&*-+()"]

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = backgroundPink
        buildKeyboard()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        preferredContentSize = CGSize(width: view.bounds.width, height: 285)
    }

    private func buildKeyboard() {
        rootStack?.removeFromSuperview()

        rootStack = UIStackView()
        rootStack.axis = .vertical
        rootStack.alignment = .fill
        rootStack.distribution = .fillEqually
        rootStack.spacing = 7
        rootStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(rootStack)

        NSLayoutConstraint.activate([
            rootStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 5),
            rootStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -5),
            rootStack.topAnchor.constraint(equalTo: view.topAnchor, constant: 7),
            rootStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -7)
        ])

        let suggestions = UIStackView()
        suggestions.axis = .horizontal
        suggestions.distribution = .fillEqually
        ["♡", "Привет!", "Как дела?", "Хорошо", "♡"].forEach {
            let label = UILabel()
            label.text = $0
            label.textColor = ink
            label.font = .systemFont(ofSize: 13, weight: .medium)
            label.textAlignment = .center
            suggestions.addArrangedSubview(label)
        }
        rootStack.addArrangedSubview(suggestions)

        let rows = numbersMode ? numberRows : (languageIsEnglish ? englishRows : russianRows)
        for (index, rowText) in rows.enumerated() {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 4
            row.distribution = .fillEqually

            if index == 2 && !numbersMode {
                row.addArrangedSubview(makeKey("⇧", action: "shift", special: true))
            }

            for character in rowText {
                let shown = uppercase && !numbersMode ? String(character).uppercased() : String(character)
                row.addArrangedSubview(makeKey("\(cat(for: character))\n\(shown)", action: "char:\(character)"))
            }

            if index == 2 && !numbersMode {
                row.addArrangedSubview(makeKey("⌫", action: "delete", special: true))
            }
            rootStack.addArrangedSubview(row)
        }

        let bottom = UIStackView()
        bottom.axis = .horizontal
        bottom.spacing = 4
        bottom.distribution = .fillEqually
        bottom.addArrangedSubview(makeKey(numbersMode ? "АБВ" : "123", action: "numbers", special: true))
        bottom.addArrangedSubview(makeKey("🌐", action: "language", special: true))
        bottom.addArrangedSubview(makeKey("☺︎", action: "emoji", special: true))
        bottom.addArrangedSubview(makeKey("🐱  Pusheen  ♡", action: "space"))
        bottom.addArrangedSubview(makeKey("↵", action: "return", special: true))
        rootStack.addArrangedSubview(bottom)
    }

    private func cat(for character: Character) -> String {
        let cats = ["🐱", "😺", "😽", "🐈", "😸", "😻", "🐾", "🎀"]
        let value = Int(character.unicodeScalars.first?.value ?? 0)
        return cats[value % cats.count]
    }

    private func makeKey(_ title: String, action: String, special: Bool = false) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.titleLabel?.numberOfLines = 2
        button.titleLabel?.textAlignment = .center
        button.titleLabel?.font = .systemFont(ofSize: title.contains("Pusheen") ? 13 : 15,
                                               weight: .semibold)
        button.setTitleColor(ink, for: .normal)
        button.backgroundColor = special ? accentPink : keyPink
        button.layer.cornerRadius = 7
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.white.withAlphaComponent(0.9).cgColor
        button.accessibilityIdentifier = action
        button.addTarget(self, action: #selector(pressed(_:)), for: .touchUpInside)
        return button
    }

    @objc private func pressed(_ sender: UIButton) {
        guard let action = sender.accessibilityIdentifier else { return }

        if action.hasPrefix("char:") {
            let raw = String(action.dropFirst(5))
            textDocumentProxy.insertText(uppercase ? raw.uppercased() : raw)
            if uppercase {
                uppercase = false
                buildKeyboard()
            }
            return
        }

        switch action {
        case "delete":
            textDocumentProxy.deleteBackward()
        case "space":
            textDocumentProxy.insertText(" ")
        case "return":
            textDocumentProxy.insertText("\n")
        case "shift":
            uppercase.toggle()
            buildKeyboard()
        case "numbers":
            numbersMode.toggle()
            buildKeyboard()
        case "language":
            languageIsEnglish.toggle()
            numbersMode = false
            buildKeyboard()
        case "emoji":
            textDocumentProxy.insertText("♡")
        default:
            break
        }
    }
}
