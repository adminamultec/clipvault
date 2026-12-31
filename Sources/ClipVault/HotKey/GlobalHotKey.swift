import Carbon
import Foundation

/// Global shortcut handler. Scaffold registers Control-V (`⌃V`) and invokes a callback.
@MainActor
final class GlobalHotKey {
    static let controlVKeyCode: UInt32 = 9 // kVK_ANSI_V
    static let controlModifier: UInt32 = UInt32(controlKey)

    private var hotKeyRef: EventHotKeyRef?
    private var handlerRef: EventHandlerRef?
    private var onPressed: (() -> Void)?

    func registerControlV(handler: @escaping () -> Void) {
        unregister()
        onPressed = handler
        // Scaffold: Carbon registration lands with the first functional pass.
        // The intended chord is Control-V, key code 9, controlKey modifier.
        _ = Self.controlVKeyCode
        _ = Self.controlModifier
        _ = hotKeyRef
        _ = handlerRef
    }

    func unregister() {
        if let hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
        }
        if let handlerRef {
            RemoveEventHandler(handlerRef)
        }
        hotKeyRef = nil
        handlerRef = nil
        onPressed = nil
    }
}
