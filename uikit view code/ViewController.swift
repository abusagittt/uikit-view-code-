//
//  ViewController.swift
//  uikit view code
//
//  Created by arkhat on 28.04.2026.
//

import UIKit
import SnapKit

class ViewController: UIViewController {
    
    lazy var displayLabel: UILabel = {
        let label = UILabel()
        label.text = "0"
        label.font = .systemFont(ofSize: 64, weight: .light)
        label.textAlignment = .right
        label.textColor = .white
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.4
        return label
    }()
    
    let buttonTitles: [[String]] = [
        ["C", "+/-", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "−"],
        ["1", "2", "3", "+"],
        ["0", ".", "="]
    ]
    
    var currentInput: String = "0"
    var previousInput: String = ""
    var currentOperator: String = ""
    var shouldResetDisplay = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.1, alpha: 1)
        setupUI()
    }
    
    func setupUI() {
        let padding: CGFloat = 16
        let spacing: CGFloat = 12
        let screenWidth = UIScreen.main.bounds.width
        let buttonSize = (screenWidth - padding * 2 - spacing * 3) / 4
        
        // Создаём все ряды кнопок
        var rowStacks: [UIStackView] = []
        
        for row in buttonTitles {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.spacing = spacing
            rowStack.distribution = .fill
            rowStack.alignment = .center
            view.addSubview(rowStack)
            
            for title in row {
                let button = makeButton(title: title, size: buttonSize)
                rowStack.addArrangedSubview(button)
                
                if title == "0" {
                    button.snp.makeConstraints { make in
                        make.width.equalTo(buttonSize * 2 + spacing)
                        make.height.equalTo(buttonSize)
                    }
                    button.contentHorizontalAlignment = .left
                    button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 26, bottom: 0, right: 0)
                } else {
                    button.snp.makeConstraints { make in
                        make.width.height.equalTo(buttonSize)
                    }
                }
            }
            
            rowStacks.append(rowStack)
        }
        
        // Прибиваем последний ряд к НИЗУ экрана
        rowStacks[4].snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(padding)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(8)
            make.height.equalTo(buttonSize)
        }
        
        // Остальные ряды — снизу вверх
        for i in stride(from: 3, through: 0, by: -1) {
            rowStacks[i].snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview().inset(padding)
                make.bottom.equalTo(rowStacks[i + 1].snp.top).offset(-spacing)
                make.height.equalTo(buttonSize)
            }
        }
        
        // Label — над первым рядом кнопок
        view.addSubview(displayLabel)
        displayLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(24)
            make.bottom.equalTo(rowStacks[0].snp.top).offset(-16)
            make.top.greaterThanOrEqualTo(view.safeAreaLayoutGuide).inset(8)
        }
    }
    
    func makeButton(title: String, size: CGFloat) -> UIButton {
        let button = UIButton()
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 30, weight: .regular)
        button.layer.cornerRadius = size / 2
        button.clipsToBounds = true
        
        switch title {
        case "÷", "×", "−", "+", "=":
            button.backgroundColor = UIColor(red: 1.0, green: 0.62, blue: 0.04, alpha: 1)
        case "C", "+/-", "%":
            button.backgroundColor = UIColor(red: 0.65, green: 0.65, blue: 0.65, alpha: 1)
            button.setTitleColor(.black, for: .normal)
        default:
            button.backgroundColor = UIColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1)
        }
        
        button.addTarget(self, action: #selector(buttonTapped(_:)), for: .touchUpInside)
        return button
    }
    
    @objc func buttonTapped(_ sender: UIButton) {
        guard let title = sender.currentTitle else { return }
        
        switch title {
        case "0"..."9":
            if currentInput == "0" || shouldResetDisplay {
                currentInput = title
                shouldResetDisplay = false
            } else {
                currentInput += title
            }
        case ".":
            if shouldResetDisplay {
                currentInput = "0."
                shouldResetDisplay = false
            } else if !currentInput.contains(".") {
                currentInput += "."
            }
        case "C":
            currentInput = "0"
            previousInput = ""
            currentOperator = ""
        case "+/-":
            if let val = Double(currentInput) {
                currentInput = formatResult(-val)
            }
        case "%":
            if let val = Double(currentInput) {
                currentInput = formatResult(val / 100)
            }
        case "÷", "×", "−", "+":
            previousInput = currentInput
            currentOperator = title
            shouldResetDisplay = true
        case "=":
            guard !currentOperator.isEmpty,
                  let a = Double(previousInput),
                  let b = Double(currentInput) else { return }
            var result: Double = 0
            switch currentOperator {
            case "÷": result = b != 0 ? a / b : 0
            case "×": result = a * b
            case "−": result = a - b
            case "+": result = a + b
            default: break
            }
            currentInput = formatResult(result)
            currentOperator = ""
            previousInput = ""
            shouldResetDisplay = true
        default: break
        }
        
        displayLabel.text = currentInput
    }
    
    func formatResult(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 && abs(value) < 1e12 {
            return String(Int(value))
        }
        return String(value)
    }
}



