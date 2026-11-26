import UIKit
import XCTest
@testable import Toast

@MainActor
final class ToastTests: XCTestCase {
    // MARK: Internal

    func testTimedToastStaysTappableUntilItHides() {
        let toast = self.makeToast()
        toast.hide(after: 0.3)

        // A delayed UIView.animate used to run setVisible(false) at once, making the toast untappable.
        XCTAssertTrue(toast.isUserInteractionEnabled)
        XCTAssertTrue(toast.isVisible)

        let hidden = self.expectation(description: "hidden after the delay")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            XCTAssertFalse(toast.isUserInteractionEnabled)
            XCTAssertFalse(toast.isVisible)
            hidden.fulfill()
        }
        self.wait(for: [hidden], timeout: 2)
    }

    func testHideWithoutDelayHidesAtOnce() {
        let toast = self.makeToast()
        toast.hide()

        XCTAssertFalse(toast.isUserInteractionEnabled)
        XCTAssertFalse(toast.isVisible)
    }

    func testTimedHideAfterAnEarlierHideDoesNothing() {
        let toast = self.makeToast()
        toast.hide(after: 0.2)
        toast.hide() // e.g. tapped before the timer ran out

        let settled = self.expectation(description: "timer fired")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            XCTAssertFalse(toast.isVisible)
            settled.fulfill()
        }
        self.wait(for: [settled], timeout: 2)
    }

    func testTapCallsOnTapAndHides() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.isHidden = false
        self.window = window

        var tapped = false
        let toast = Toast.present("Hello", duration: .long, in: window) { tapped = true }

        toast?.tapHandler()

        XCTAssertTrue(tapped)
        XCTAssertEqual(toast?.isVisible, false)
    }

    // MARK: Private

    private var window: UIWindow?

    private func makeToast() -> Toast {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.isHidden = false
        self.window = window
        return Toast(text: "Hello", imageName: "info.circle").show(in: window)
    }
}
