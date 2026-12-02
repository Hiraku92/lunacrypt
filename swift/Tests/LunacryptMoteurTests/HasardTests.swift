import XCTest
@testable import LunacryptMoteur

/// Le hasard « semé » doit donner exactement les nombres du JS (mêmes salles, même Nuit du jour).
/// Valeurs de référence calculées avec le code JS d'origine (node).
final class HasardTests: XCTestCase {
    func testHash32CommeLeJS() {
        let attendus: [(Double, Double)] = [(0, 0), (1, 824515495), (12345, 1747545881), (53088715220097, 521860903),
                                            (1000007908, 912304222), (-5, 3253613923), (3700000000000, 2554015857)]
        for (n, v) in attendus { XCTAssertEqual(hash32(n), v, "hash32(\(n))") }
    }
    func testAleaSemeCommeLeJS() {
        let r = aleaSeme(hash32(42))
        let attendus = [0.18946275836788118, 0.6580629078671336, 0.31931386212818325, 0.0815762197598815, 0.8772055804729462]
        for v in attendus { XCTAssertEqual(r(), v, accuracy: 1e-15) }
    }
    func testArrondiJS() {
        XCTAssertEqual(Math.round(2.5), 3); XCTAssertEqual(Math.round(-2.5), -2); XCTAssertEqual(Math.round(-0.4), 0)
    }
}
