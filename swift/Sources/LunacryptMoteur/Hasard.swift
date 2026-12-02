import Foundation

// Équivalents des fonctions mathématiques du JS, avec la même sémantique (Math.round arrondit .5 vers le haut,
// Math.imul et les décalages travaillent sur 32 bits). Le hasard « libre » (Math.random) passe par un générateur
// du moteur que les tests peuvent fixer ; le hasard « semé » (aleaSeme) donne exactement les nombres du JS.

public enum Math {
    public static let PI = Double.pi
    private static var etat: UInt64 = 0x9E3779B97F4A7C15

    /// fixe le hasard libre (tests, parties rejouées)
    public static func semer(_ graine: UInt64) { etat = graine == 0 ? 0x9E3779B97F4A7C15 : graine }
    /// 0 ≤ x < 1
    public static func random() -> Double {
        // xorshift64*
        etat ^= etat >> 12; etat ^= etat << 25; etat ^= etat >> 27
        let v = etat &* 2685821657736338717
        return Double(v >> 11) / 9007199254740992.0
    }
    @inline(__always) public static func floor(_ x: Double) -> Double { x.rounded(.down) }
    @inline(__always) public static func ceil(_ x: Double) -> Double { x.rounded(.up) }
    @inline(__always) public static func round(_ x: Double) -> Double { (x + 0.5).rounded(.down) }
    @inline(__always) public static func abs(_ x: Double) -> Double { Swift.abs(x) }
    @inline(__always) public static func sqrt(_ x: Double) -> Double { x.squareRoot() }
    @inline(__always) public static func sin(_ x: Double) -> Double { Foundation.sin(x) }
    @inline(__always) public static func cos(_ x: Double) -> Double { Foundation.cos(x) }
    @inline(__always) public static func atan2(_ y: Double, _ x: Double) -> Double { Foundation.atan2(y, x) }
    @inline(__always) public static func pow(_ x: Double, _ y: Double) -> Double { Foundation.pow(x, y) }
    @inline(__always) public static func hypot(_ x: Double, _ y: Double) -> Double { (x * x + y * y).squareRoot() }
    @inline(__always) public static func sign(_ x: Double) -> Double { x > 0 ? 1 : (x < 0 ? -1 : 0) }
    @inline(__always) public static func min(_ a: Double, _ b: Double) -> Double { a < b ? a : b }
    @inline(__always) public static func max(_ a: Double, _ b: Double) -> Double { a > b ? a : b }
    @inline(__always) public static func imul(_ a: Int32, _ b: Int32) -> Int32 { a &* b }
}

/// ToInt32 du JS (x | 0) pour un nombre quelconque
@inline(__always) public func versInt32(_ x: Double) -> Int32 {
    if !x.isFinite { return 0 }
    let m = x.truncatingRemainder(dividingBy: 4294967296)
    return Int32(truncatingIfNeeded: Int64(m))
}

/// même résultat que hash32 du JS (entier 0 … 2³²−1)
public func hash32(_ n0: Double) -> Double {
    var n = versInt32(n0)
    n = Math.imul(n ^ Int32(bitPattern: UInt32(bitPattern: n) >> 16), 0x45d9f3b)
    n = Math.imul(n ^ Int32(bitPattern: UInt32(bitPattern: n) >> 16), 0x45d9f3b)
    return Double(UInt32(bitPattern: n ^ Int32(bitPattern: UInt32(bitPattern: n) >> 16)))
}

/// générateur semé (mulberry32), identique à aleaSeme du JS
public func aleaSeme(_ graine: Double) -> () -> Double {
    var seed = versInt32(graine)
    return {
        seed = seed &+ 0x6D2B79F5
        let s = UInt32(bitPattern: seed)
        var t = Math.imul(Int32(bitPattern: s ^ (s >> 15)), 1 | seed)
        let tu = UInt32(bitPattern: t)
        t = (t &+ Math.imul(Int32(bitPattern: tu ^ (tu >> 7)), 61 | t)) ^ t
        let r = UInt32(bitPattern: t) ^ (UInt32(bitPattern: t) >> 14)
        return Double(r) / 4294967296
    }
}
