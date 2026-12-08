import ApplicationServices

/// Safe Accessibility attribute readers. CoreFoundation values are verified with `CFGetTypeID` before bridging
/// so unexpected app responses return `nil` rather than crashing.
enum AX {
    static func attr(_ el: AXUIElement, _ name: String) -> AnyObject? {
        var v: CFTypeRef?
        return AXUIElementCopyAttributeValue(el, name as CFString, &v) == .success ? v : nil
    }

    static func element(_ el: AXUIElement, _ name: String) -> AXUIElement? {
        guard let v = attr(el, name), CFGetTypeID(v) == AXUIElementGetTypeID() else { return nil }
        return (v as! AXUIElement)
    }

    static func elements(_ el: AXUIElement, _ name: String) -> [AXUIElement]? {
        guard let arr = attr(el, name) as? [AnyObject] else { return nil }
        let out = arr.compactMap { v -> AXUIElement? in
            CFGetTypeID(v) == AXUIElementGetTypeID() ? (v as! AXUIElement) : nil
        }
        return !arr.isEmpty && out.isEmpty ? nil : out
    }

    static func parent(_ el: AXUIElement) -> AXUIElement? {
        element(el, kAXParentAttribute)
    }

    static func role(_ el: AXUIElement) -> String? {
        attr(el, kAXRoleAttribute) as? String
    }

    static func position(_ el: AXUIElement) -> CGPoint? {
        var pt = CGPoint.zero
        return value(el, kAXPositionAttribute, .cgPoint, &pt) ? pt : nil
    }

    static func frame(_ el: AXUIElement) -> CGRect? {
        var pt = CGPoint.zero, sz = CGSize.zero
        guard value(el, kAXPositionAttribute, .cgPoint, &pt),
              value(el, kAXSizeAttribute, .cgSize, &sz) else { return nil }
        return CGRect(origin: pt, size: sz)
    }

    static func double(_ el: AXUIElement, _ name: String) -> Double? {
        (attr(el, name) as? NSNumber)?.doubleValue
    }

    static func bool(_ el: AXUIElement, _ name: String) -> Bool? {
        (attr(el, name) as? NSNumber)?.boolValue
    }

    private static func value(_ el: AXUIElement, _ name: String, _ type: AXValueType, _ out: UnsafeMutableRawPointer) -> Bool {
        guard let v = attr(el, name), CFGetTypeID(v) == AXValueGetTypeID() else { return false }
        return AXValueGetValue(v as! AXValue, type, out)
    }
}
