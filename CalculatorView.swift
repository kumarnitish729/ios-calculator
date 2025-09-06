import SwiftUI

// MARK: - Calculator Brain
class CalculatorBrain: ObservableObject {
    @Published var display = "0"
    
    private var currentNumber: Double = 0
    private var previousNumber: Double = 0
    private var operation: Operation? = nil
    private var shouldResetDisplay = false
    
    enum Operation {
        case add, subtract, multiply, divide
    }
    
    func buttonPressed(_ button: CalculatorButton) {
        switch button {
        case .digit(let number):
            handleDigit(number)
        case .decimal:
            handleDecimal()
        case .operation(let op):
            handleOperation(op)
        case .equals:
            handleEquals()
        case .clear:
            handleClear()
        case .plusMinus:
            handlePlusMinus()
        case .percentage:
            handlePercentage()
        }
    }
    
    private func handleDigit(_ digit: Int) {
        if shouldResetDisplay {
            display = String(digit)
            shouldResetDisplay = false
        } else {
            if display == "0" {
                display = String(digit)
            } else if display.count < 9 {
                display += String(digit)
            }
        }
        currentNumber = Double(display) ?? 0
    }
    
    private func handleDecimal() {
        if shouldResetDisplay {
            display = "0."
            shouldResetDisplay = false
        } else if !display.contains(".") {
            display += "."
        }
    }
    
    private func handleOperation(_ op: Operation) {
        if operation != nil {
            handleEquals()
        }
        previousNumber = currentNumber
        operation = op
        shouldResetDisplay = true
    }
    
    private func handleEquals() {
        guard let operation = operation else { return }
        
        var result: Double = 0
        switch operation {
        case .add:
            result = previousNumber + currentNumber
        case .subtract:
            result = previousNumber - currentNumber
        case .multiply:
            result = previousNumber * currentNumber
        case .divide:
            if currentNumber != 0 {
                result = previousNumber / currentNumber
            } else {
                display = "Error"
                return
            }
        }
        
        display = formatNumber(result)
        currentNumber = result
        self.operation = nil
        shouldResetDisplay = true
    }
    
    private func handleClear() {
        display = "0"
        currentNumber = 0
        previousNumber = 0
        operation = nil
        shouldResetDisplay = false
    }
    
    private func handlePlusMinus() {
        currentNumber = -currentNumber
        display = formatNumber(currentNumber)
    }
    
    private func handlePercentage() {
        currentNumber = currentNumber / 100
        display = formatNumber(currentNumber)
    }
    
    private func formatNumber(_ number: Double) -> String {
        if number.truncatingRemainder(dividingBy: 1) == 0 && abs(number) < 1e9 {
            return String(format: "%.0f", number)
        } else {
            let formatter = NumberFormatter()
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 8
            formatter.numberStyle = .decimal
            return formatter.string(from: NSNumber(value: number)) ?? "0"
        }
    }
}

// MARK: - Calculator Button
enum CalculatorButton {
    case digit(Int)
    case operation(CalculatorBrain.Operation)
    case decimal
    case equals
    case clear
    case plusMinus
    case percentage
    
    var title: String {
        switch self {
        case .digit(let num):
            return String(num)
        case .decimal:
            return "."
        case .operation(let op):
            switch op {
            case .add: return "+"
            case .subtract: return "−"
            case .multiply: return "×"
            case .divide: return "÷"
            }
        case .equals:
            return "="
        case .clear:
            return "AC"
        case .plusMinus:
            return "±"
        case .percentage:
            return "%"
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .digit, .decimal:
            return Color(UIColor.darkGray)
        case .operation, .equals:
            return .orange
        case .clear, .plusMinus, .percentage:
            return Color(UIColor.lightGray)
        }
    }
    
    var foregroundColor: Color {
        switch self {
        case .clear, .plusMinus, .percentage:
            return .black
        default:
            return .white
        }
    }
}

// MARK: - Button View
struct CalculatorButtonView: View {
    let button: CalculatorButton
    let action: () -> Void
    let isWide: Bool
    
    init(button: CalculatorButton, isWide: Bool = false, action: @escaping () -> Void) {
        self.button = button
        self.isWide = isWide
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            Text(button.title)
                .font(.system(size: 32, weight: .medium))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .foregroundColor(button.foregroundColor)
                .background(button.backgroundColor)
                .cornerRadius(isWide ? 40 : 100)
        }
    }
}

// MARK: - Main Calculator View
struct CalculatorView: View {
    @StateObject private var brain = CalculatorBrain()
    
    let buttons: [[CalculatorButton]] = [
        [.clear, .plusMinus, .percentage, .operation(.divide)],
        [.digit(7), .digit(8), .digit(9), .operation(.multiply)],
        [.digit(4), .digit(5), .digit(6), .operation(.subtract)],
        [.digit(1), .digit(2), .digit(3), .operation(.add)],
        [.digit(0), .decimal, .equals]
    ]
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 12) {
                Spacer()
                
                // Display
                HStack {
                    Spacer()
                    Text(brain.display)
                        .font(.system(size: 70, weight: .light))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
                
                // Buttons
                ForEach(0..<buttons.count, id: \.self) { row in
                    HStack(spacing: 12) {
                        ForEach(0..<buttons[row].count, id: \.self) { col in
                            let button = buttons[row][col]
                            
                            if button.title == "0" {
                                CalculatorButtonView(
                                    button: button,
                                    isWide: true
                                ) {
                                    brain.buttonPressed(button)
                                }
                                .frame(height: 80)
                                .frame(maxWidth: .infinity)
                            } else {
                                CalculatorButtonView(button: button) {
                                    brain.buttonPressed(button)
                                }
                                .frame(width: 80, height: 80)
                            }
                        }
                    }
                }
                
                Spacer(minLength: 30)
            }
            .padding()
        }
    }
}

// MARK: - App Entry Point
@main
struct CalculatorApp: App {
    var body: some Scene {
        WindowGroup {
            CalculatorView()
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - Preview
struct CalculatorView_Previews: PreviewProvider {
    static var previews: some View {
        CalculatorView()
    }
}