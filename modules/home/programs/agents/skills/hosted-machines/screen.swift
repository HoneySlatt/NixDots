// The pointer and keyboard of a hosted Mac, in the screenshot's pixels (`screencapture -x` takes it):
// swiftc screen.swift -o screen; ./screen click <x> <y> | key <virtual key code, such as 53 for Escape>
import CoreGraphics
import Foundation

func post(_ event: CGEvent?) {
    guard let event else { fatalError("the system gives no event") }
    event.post(tap: .cghidEventTap)
    usleep(100_000)
}

let words = CommandLine.arguments.dropFirst()
let numbers = words.dropFirst().compactMap { Double($0) }
switch (words.first, numbers.count) {
case ("click", 2):
    let at = CGPoint(x: numbers[0], y: numbers[1])
    for kind in [CGEventType.mouseMoved, .leftMouseDown, .leftMouseUp] {
        post(CGEvent(mouseEventSource: nil, mouseType: kind, mouseCursorPosition: at, mouseButton: .left))
    }
case ("key", 1):
    for down in [true, false] {
        post(CGEvent(keyboardEventSource: nil, virtualKey: CGKeyCode(numbers[0]), keyDown: down))
    }
default:
    fatalError("screen click <x> <y> | key <code>")
}
