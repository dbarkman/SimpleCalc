import Foundation
import Testing
@testable import SimpleCalc

extension Locale {
    static let us = Locale(identifier: "en_US")
    static let germany = Locale(identifier: "de_DE")
    static let france = Locale(identifier: "fr_FR")
}

@Suite("Calculator math")
struct CalculatorTests {

    // MARK: Basic ops

    @Test func add() {
        let c = Calculator(locale: .us)
        c.digit(2); c.setOp(.add); c.digit(3); c.equals()
        #expect(c.display == "5")
    }

    @Test func subtract() {
        let c = Calculator(locale: .us)
        c.digit(9); c.setOp(.sub); c.digit(4); c.equals()
        #expect(c.display == "5")
    }

    @Test func multiply() {
        let c = Calculator(locale: .us)
        c.digit(6); c.setOp(.mul); c.digit(7); c.equals()
        #expect(c.display == "42")
    }

    @Test func divide() {
        let c = Calculator(locale: .us)
        c.digit(8); c.setOp(.div); c.digit(2); c.equals()
        #expect(c.display == "4")
    }

    @Test func divideByZero() {
        let c = Calculator(locale: .us)
        c.digit(5); c.setOp(.div); c.digit(0); c.equals()
        #expect(c.display == "Error")
    }

    // MARK: Multi-digit + chained

    @Test func multiDigitAdd() {
        let c = Calculator(locale: .us)
        c.digit(2); c.digit(4); c.setOp(.add); c.digit(8); c.equals()
        #expect(c.display == "32")
    }

    @Test func reportedBug_1_plus_24_plus_8() {
        let c = Calculator(locale: .us)
        c.digit(1); c.setOp(.add); c.digit(2); c.digit(4); c.setOp(.add); c.digit(8); c.equals()
        #expect(c.display == "33", "1 + 24 + 8 must equal 33 (reported by user)")
    }

    @Test func chainedFiveTerms() {
        let c = Calculator(locale: .us)
        c.digit(1); c.setOp(.add)
        c.digit(2); c.setOp(.add)
        c.digit(3); c.setOp(.add)
        c.digit(4); c.setOp(.add)
        c.digit(5); c.equals()
        #expect(c.display == "15")
    }

    @Test func precedenceMulBeforeAdd() {
        let c = Calculator(locale: .us)
        c.digit(2); c.setOp(.add); c.digit(3); c.setOp(.mul); c.digit(4); c.equals()
        #expect(c.display == "14", "PEMDAS: 2 + 3 * 4 = 14")
    }

    @Test func precedenceMulFirst() {
        let c = Calculator(locale: .us)
        c.digit(5); c.setOp(.mul); c.digit(5); c.setOp(.add); c.digit(3); c.equals()
        #expect(c.display == "28", "5 * 5 + 3 = 28")
    }

    @Test func precedenceAddThenMul() {
        let c = Calculator(locale: .us)
        c.digit(3); c.setOp(.add); c.digit(5); c.setOp(.mul); c.digit(5); c.equals()
        #expect(c.display == "28", "3 + 5 * 5 = 28 (not 40)")
    }

    @Test func precedenceMultipleMulAndAdd() {
        let c = Calculator(locale: .us)
        c.digit(2); c.setOp(.mul); c.digit(3); c.setOp(.add); c.digit(4); c.setOp(.mul); c.digit(5); c.equals()
        #expect(c.display == "26", "2*3 + 4*5 = 26")
    }

    @Test func precedenceDivBeforeSub() {
        let c = Calculator(locale: .us)
        c.digit(2); c.digit(0); c.setOp(.sub); c.digit(1); c.digit(0); c.setOp(.div); c.digit(2); c.equals()
        #expect(c.display == "15", "20 - 10 / 2 = 15")
    }

    // MARK: Parentheses

    @Test func parensOverridePrecedence() {
        let c = Calculator(locale: .us)
        c.openParen(); c.digit(2); c.setOp(.add); c.digit(3); c.closeParen(); c.setOp(.mul); c.digit(4); c.equals()
        #expect(c.display == "20", "(2+3)*4 = 20")
    }

    @Test func nestedParens() {
        let c = Calculator(locale: .us)
        c.openParen(); c.openParen(); c.digit(1); c.setOp(.add); c.digit(2); c.closeParen(); c.setOp(.mul); c.openParen(); c.digit(3); c.setOp(.add); c.digit(4); c.closeParen(); c.closeParen(); c.equals()
        #expect(c.display == "21", "((1+2)*(3+4)) = 21")
    }

    @Test func parensMidExpression() {
        let c = Calculator(locale: .us)
        c.digit(2); c.setOp(.add); c.openParen(); c.digit(3); c.setOp(.mul); c.digit(4); c.closeParen(); c.equals()
        #expect(c.display == "14", "2 + (3*4) = 14")
    }

    @Test func parensImplicitMultiplyAfterNumber() {
        let c = Calculator(locale: .us)
        c.digit(5); c.openParen(); c.digit(2); c.setOp(.add); c.digit(3); c.closeParen(); c.equals()
        #expect(c.display == "25", "5(2+3) implicit-mul = 25")
    }

    // MARK: Decimal

    @Test func decimalAdd() {
        let c = Calculator(locale: .us)
        c.digit(1); c.decimal(); c.digit(5); c.setOp(.add); c.digit(2); c.decimal(); c.digit(5); c.equals()
        #expect(c.display == "4")
    }

    @Test func decimalNoDoubleDot() {
        let c = Calculator(locale: .us)
        c.digit(1); c.decimal(); c.decimal(); c.digit(5)
        #expect(c.display == "1.5")
    }

    // MARK: Negate / percent

    @Test func negateCurrent() {
        let c = Calculator(locale: .us)
        c.digit(5); c.negate()
        #expect(c.display == "-5")
        c.negate()
        #expect(c.display == "5")
    }

    @Test func negateThenAdd() {
        let c = Calculator(locale: .us)
        c.digit(5); c.negate(); c.setOp(.add); c.digit(3); c.equals()
        #expect(c.display == "-2")
    }

    @Test func percent() {
        let c = Calculator(locale: .us)
        c.digit(5); c.digit(0); c.percent()
        #expect(c.display == "0.5")
    }

    @Test func percentSubtractsAsFractionOfLhs() {
        let c = Calculator(locale: .us)
        c.digit(1); c.digit(0); c.digit(0); c.setOp(.sub); c.digit(2); c.digit(0); c.percent()
        #expect(c.display == "80", "100 - 20% shows running 80 (live eval, no auto-equals)")
        c.equals()
        #expect(c.display == "80")
    }

    @Test func percentAddsAsFractionOfLhs() {
        let c = Calculator(locale: .us)
        c.digit(1); c.digit(0); c.digit(0); c.setOp(.add); c.digit(2); c.digit(0); c.percent()
        #expect(c.display == "120", "100 + 20% shows running 120 (live eval, no auto-equals)")
        c.equals()
        #expect(c.display == "120")
    }

    @Test func percentMultipliesAsLiteralFraction() {
        let c = Calculator(locale: .us)
        c.digit(1); c.digit(0); c.digit(0); c.setOp(.mul); c.digit(2); c.digit(0); c.percent(); c.equals()
        #expect(c.display == "20", "100 × 20% = 20")
    }

    // MARK: Backspace (atom-by-atom)

    @Test func backspaceDigitsThenOpThenDigits() {
        let c = Calculator(locale: .us)
        c.digit(1); c.setOp(.add); c.digit(2); c.digit(4); c.setOp(.add); c.digit(8)
        #expect(c.expressionText == "1 + 24 + 8")
        c.backspace()
        #expect(c.expressionText == "1 + 24 +", "should peel '8' first")
        c.backspace()
        #expect(c.expressionText == "1 + 24", "should peel trailing '+'")
        c.backspace()
        #expect(c.expressionText == "1 + 2", "should peel one digit of 24")
        c.backspace()
        #expect(c.expressionText == "1 +", "should peel remaining digit")
        c.backspace()
        #expect(c.expressionText == "1", "should peel '+'")
    }

    @Test func backspaceClearsToZero() {
        let c = Calculator(locale: .us)
        c.digit(7); c.backspace()
        #expect(c.display == "0")
    }

    // MARK: Continue from result

    @Test func continueFromLastResult() {
        let c = Calculator(locale: .us)
        c.digit(2); c.setOp(.add); c.digit(3); c.equals()
        #expect(c.display == "5")
        c.setOp(.mul); c.digit(4); c.equals()
        #expect(c.display == "20")
    }

    @Test func digitAfterEqualsRestarts() {
        let c = Calculator(locale: .us)
        c.digit(2); c.setOp(.add); c.digit(3); c.equals()
        c.digit(9)
        #expect(c.display == "9")
        #expect(c.expressionText == "9")
    }

    // MARK: Clear

    @Test func clearWipesEverything() {
        let c = Calculator(locale: .us)
        c.digit(1); c.setOp(.add); c.digit(2); c.clear()
        #expect(c.display == "0")
        #expect(c.expressionText == "")
    }

    // MARK: Op replacement

    @Test func consecutiveOpReplacesLast() {
        let c = Calculator(locale: .us)
        c.digit(5); c.setOp(.add); c.setOp(.mul); c.digit(3); c.equals()
        #expect(c.display == "15", "5 +(replaced by ×) 3 = 15")
    }

    // MARK: Regression — reported bug 2026-05-14

    @Test func reportedBug_BackspaceThroughOpThenContinue() {
        let c = Calculator(locale: .us)
        c.digit(1); c.setOp(.add); c.digit(2); c.setOp(.add); c.digit(3)
        c.backspace(); c.backspace(); c.backspace()
        c.digit(4); c.setOp(.add); c.digit(8); c.equals()
        #expect(c.display == "13", "1+2+3 then BKSP×3 then 4+8 = 13")
    }

    @Test func droppedBackspaceMustNotProduceAdjacentNumbers() {
        let c = Calculator(locale: .us)
        c.digit(1); c.setOp(.add); c.digit(2); c.setOp(.add); c.digit(3)
        c.backspace(); c.backspace()
        c.digit(4); c.setOp(.add); c.digit(8); c.equals()
        #expect(c.display == "13", "Even if a backspace is dropped, must not silently drop a number")
    }

    @Test func backspaceTrailingOpRevealsPreviousOperand() {
        let c = Calculator(locale: .us)
        c.digit(1); c.setOp(.add); c.digit(2); c.setOp(.add)
        #expect(c.display == "3", "After '1 + 2 +', display shows running result 3")
        c.backspace()
        #expect(c.display == "2", "After backspace removes trailing '+', display reverts to last operand 2")
    }

    // MARK: Paste

    @Test func pasteKeepsPendingExpression() {
        let c = Calculator(locale: .us)
        c.digit(1); c.digit(2); c.setOp(.add)
        #expect(c.paste("3"))
        c.equals()
        #expect(c.display == "15", "12 + paste(3) = 15")
    }

    @Test func pasteReplacesTypedOperand() {
        let c = Calculator(locale: .us)
        c.digit(1); c.digit(2); c.setOp(.add); c.digit(4); c.digit(5)
        c.paste("3"); c.equals()
        #expect(c.display == "15")
    }

    @Test func pasteAfterResultStartsFresh() {
        let c = Calculator(locale: .us)
        c.digit(5); c.setOp(.add); c.digit(3); c.equals()
        c.paste("2"); c.setOp(.add); c.digit(1); c.equals()
        #expect(c.display == "3")
    }

    @Test func pasteAfterCloseParenMultiplies() {
        let c = Calculator(locale: .us)
        c.openParen(); c.digit(2); c.setOp(.add); c.digit(3); c.closeParen()
        c.paste("4"); c.equals()
        #expect(c.display == "20")
    }

    @Test func pasteCleansFormatting() {
        let c = Calculator(locale: .us)
        c.paste(" $1,234.50 \n")
        #expect(c.display == "1,234.50")
        c.paste("+5"); #expect(c.display == "5")
        c.paste("-.5"); #expect(c.display == "-0.5")
        c.paste("€1,250"); #expect(c.display == "1,250")
    }

    @Test func pasteScientificAndLongNumbers() {
        let c = Calculator(locale: .us)
        c.paste("1e5"); #expect(c.display == "100,000")
        c.paste("1e20"); #expect(c.display == "100,000,000,000,000,000,000")
        c.paste("12345678901234567"); #expect(c.display == "12,345,678,901,234,600", "rounded to 15 significant digits, never truncated")
    }

    @Test func pasteRejectsNonNumbers() {
        let c = Calculator(locale: .us)
        c.digit(9)
        for junk in ["abc", "nan", "inf", "(2+3)", "", "  "] {
            #expect(!c.paste(junk), "\(junk) must be rejected")
            #expect(c.display == "9", "\(junk) must not change the display")
        }
    }

    // MARK: Parentheses edge cases

    @Test func unmatchedCloseParenIgnored() {
        let c = Calculator(locale: .us)
        c.digit(2); c.setOp(.add); c.digit(3); c.closeParen(); c.equals()
        #expect(c.display == "5")
    }

    @Test func closeParenAfterOperatorIgnored() {
        let c = Calculator(locale: .us)
        c.openParen(); c.digit(2); c.setOp(.add); c.closeParen(); c.digit(3); c.closeParen(); c.equals()
        #expect(c.display == "5")
    }

    // MARK: Error state

    @Test func operatorAfterErrorIgnored() {
        let c = Calculator(locale: .us)
        c.digit(5); c.setOp(.div); c.digit(0); c.equals()
        c.setOp(.add)
        #expect(c.display == "Error")
        c.digit(7)
        #expect(c.display == "7", "a digit after Error starts fresh")
    }

    // MARK: History reload

    @Test func loadEntryShowsResult() {
        let c = Calculator(locale: .us)
        c.loadEntry(Calculator.HistoryEntry(expression: "1,234 × 2", result: "2,468"))
        #expect(c.display == "2,468")
        #expect(c.expressionText == "1,234 × 2")
        c.equals()
        #expect(c.display == "2,468")
    }

    // MARK: Display grouping

    @Test func hugeResultIsGrouped() {
        let c = Calculator(locale: .us)
        for _ in 0..<10 { c.digit(9) }
        c.setOp(.mul)
        for _ in 0..<10 { c.digit(9) }
        c.equals()
        #expect(c.display == "99,999,999,980,000,000,000")
    }
}

@Suite("Regional number formats")
struct RegionTests {

    /// Types a plain number like "1234.5" on the keypad.
    private func type(_ s: String, into c: Calculator) {
        for ch in s {
            if ch == "." { c.decimal() } else { c.digit(Int(String(ch))!) }
        }
    }

    @Test func germanDisplayUsesCommaDecimalAndDotGrouping() {
        let c = Calculator(locale: .germany)
        type("1234.5", into: c)
        #expect(c.display == "1.234,5")
        #expect(c.decimalSeparator == ",")
        c.setOp(.add); c.digit(1); c.equals()
        #expect(c.display == "1.235,5")
    }

    @Test func frenchDisplayUsesSpaceGrouping() {
        let c = Calculator(locale: .france)
        type("1234567.25", into: c)
        #expect(c.display == "1\u{202F}234\u{202F}567,25")
    }

    @Test func longResultInGermany() {
        let c = Calculator(locale: .germany)
        c.digit(1); c.setOp(.div); c.digit(3); c.equals()
        #expect(c.display == "0,333333333333333")
        c.decimalPlaces = 2
        #expect(c.display == "≈ 0,33")
    }

    @Test func resultChainsInGermany() {
        let c = Calculator(locale: .germany)
        c.digit(1); c.digit(0); c.setOp(.div); c.digit(4); c.equals()
        c.setOp(.mul); c.digit(2); c.equals()
        #expect(c.display == "5")
    }

    @Test func copyUsesRegionDecimalWithoutGrouping() {
        let de = Calculator(locale: .germany)
        type("1234.5", into: de)
        #expect(de.copyText == "1234,5")
        let us = Calculator(locale: .us)
        type("1234.5", into: us)
        #expect(us.copyText == "1234.5")
    }

    @Test func historyStoresPlainResultAndShowsRegionStyle() {
        let c = Calculator(locale: .germany)
        c.digit(1); c.digit(0); c.setOp(.div); c.digit(4); c.equals()
        let entry = c.history[0]
        #expect(entry.result == "2.5")
        #expect(c.resultText(for: entry) == "2,5")
        #expect(Calculator.value(ofResult: entry.result) == 2.5)
        #expect(Calculator.plainResult(entry.result) == "2.5")
    }

    @Test func historyExpressionFollowsRegion() {
        let c = Calculator(locale: .us)
        type("1234.5", into: c); c.setOp(.add); c.digit(1); c.equals()
        let entry = c.history[0]
        #expect(c.expressionText(for: entry) == "1,234.5 + 1")
        c.locale = .germany
        #expect(c.expressionText(for: entry) == "1.234,5 + 1")
        #expect(c.resultText(for: entry) == "1.235,5")
    }

    @Test func oldGroupedHistoryResultsStillWork() {
        let c = Calculator(locale: .germany)
        let old = Calculator.HistoryEntry(expression: "1,234 × 2", result: "≈ 2,468.25")
        #expect(Calculator.value(ofResult: old.result) == 2468.25)
        #expect(c.resultText(for: old) == "≈ 2.468,25")
    }

    @Test func germanPaste() {
        let c = Calculator(locale: .germany)
        c.paste("1.234,56"); #expect(c.display == "1.234,56")
        c.paste("2,5"); #expect(c.display == "2,5")
        c.paste("1.234"); #expect(c.display == "1.234", "a lone dot before three digits groups thousands")
        c.paste("0.125"); #expect(c.display == "0,125")
        c.paste("12,5 €"); #expect(c.display == "12,5")
    }

    @Test func usPasteOfOtherStyles() {
        let c = Calculator(locale: .us)
        c.paste("1.234,56"); #expect(c.display == "1,234.56")
        c.paste("2,5"); #expect(c.display == "2.5")
        c.paste("1,234"); #expect(c.display == "1,234")
        c.paste("1\u{202F}234,5"); #expect(c.display == "1,234.5")
        c.paste("1'234.50"); #expect(c.display == "1,234.50")
        c.paste("١٢٣٫٥"); #expect(c.display == "123.5", "Arabic-Indic digits")
        c.paste("−7"); #expect(c.display == "-7")
    }

    @Test func pasteRejectsTwoDecimalPoints() {
        let c = Calculator(locale: .us)
        c.digit(9)
        #expect(!c.paste("1,2.3.4"))
        #expect(c.display == "9")
    }

    @Test func arabicRegionKeepsWesternDigits() {
        let c = Calculator(locale: Locale(identifier: "ar_EG"))
        type("1234", into: c)
        #expect(c.display.allSatisfy { $0.isASCII || !$0.isNumber })
    }
}
