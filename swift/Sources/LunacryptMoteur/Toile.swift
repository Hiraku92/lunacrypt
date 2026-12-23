import Foundation

// Image RGBA en mémoire, avec la petite partie du « canvas 2D » du navigateur dont le jeu se sert :
// fillStyle / globalAlpha / fillRect / drawImage / save / restore / translate / rotate / scale / clip (rectangle)
// et putImageData. Les noms reprennent ceux du canvas pour que le portage du JS reste ligne à ligne.

public struct Couleur: Equatable {
    public var r: Float, g: Float, b: Float, a: Float
    public init(r: Float, g: Float, b: Float, a: Float = 1) { self.r = r; self.g = g; self.b = b; self.a = a }

    private static var cache: [String: Couleur] = [:]
    /// '#rgb' ou '#rrggbb'
    public static func hex(_ s: String) -> Couleur {
        if let c = cache[s] { return c }
        var h = s.hasPrefix("#") ? String(s.dropFirst()) : s
        if h.count == 3 { h = h.map { "\($0)\($0)" }.joined() }
        let v = UInt32(h, radix: 16) ?? 0
        let c = Couleur(r: Float((v >> 16) & 255) / 255, g: Float((v >> 8) & 255) / 255, b: Float(v & 255) / 255)
        if cache.count > 4000 { cache.removeAll() }
        cache[s] = c
        return c
    }
}

/// Transformation affine du canvas : x' = a·x + c·y + e ; y' = b·x + d·y + f
struct Affine {
    var a: Double = 1, b: Double = 0, c: Double = 0, d: Double = 1, e: Double = 0, f: Double = 0
    var simple: Bool { b == 0 && c == 0 }   // pas de rotation (déplacement et agrandissement seulement)
    func appliquer(_ x: Double, _ y: Double) -> (Double, Double) { (a * x + c * y + e, b * x + d * y + f) }
    func inverse() -> Affine {
        let det = a * d - b * c
        if det == 0 { return Affine() }
        let ia = d / det, ib = -b / det, ic = -c / det, id = a / det
        return Affine(a: ia, b: ib, c: ic, d: id, e: -(ia * e + ic * f), f: -(ib * e + id * f))
    }
    func fois(_ m: Affine) -> Affine {   // self × m (m appliquée d'abord)
        Affine(a: a * m.a + c * m.b, b: b * m.a + d * m.b, c: a * m.c + c * m.d, d: b * m.c + d * m.d,
               e: a * m.e + c * m.f + e, f: b * m.e + d * m.f + f)
    }
}

public final class Toile {
    public private(set) var width: Int
    public private(set) var height: Int
    /// pixels RGBA non prémultipliés, 4 octets par pixel, ligne par ligne
    public private(set) var pixels: [UInt8]

    public var fillStyle: String = "#000000" { didSet { couleur = Couleur.hex(fillStyle) } }
    public var globalAlpha: Double = 1
    public var imageSmoothingEnabled = false   // toujours sans lissage (pixel art)
    private var couleur = Couleur(r: 0, g: 0, b: 0)
    private var transfo = Affine()
    private var decoupe: (x0: Int, y0: Int, x1: Int, y1: Int)? = nil
    private var pile: [(Affine, Double, String, (x0: Int, y0: Int, x1: Int, y1: Int)?)] = []
    private var cheminRect: (Double, Double, Double, Double)? = nil

    public init(_ w: Int, _ h: Int) {
        width = max(1, w); height = max(1, h)
        pixels = [UInt8](repeating: 0, count: width * height * 4)
    }

    /// comme « canvas.width = … » : redimensionne et efface tout, état remis à zéro
    public func redimensionner(_ w: Int, _ h: Int) {
        width = max(1, w); height = max(1, h)
        pixels = [UInt8](repeating: 0, count: width * height * 4)
        transfo = Affine(); decoupe = nil; pile = []; globalAlpha = 1; fillStyle = "#000000"
    }

    // ------------------------------------------------------------------ état
    public func save() { pile.append((transfo, globalAlpha, fillStyle, decoupe)) }
    public func restore() {
        guard let s = pile.popLast() else { return }
        transfo = s.0; globalAlpha = s.1; fillStyle = s.2; decoupe = s.3
    }
    public func translate(_ x: Double, _ y: Double) { transfo = transfo.fois(Affine(e: x, f: y)) }
    public func scale(_ x: Double, _ y: Double) { transfo = transfo.fois(Affine(a: x, d: y)) }
    public func rotate(_ ang: Double) {
        let co = cos(ang), si = sin(ang)
        transfo = transfo.fois(Affine(a: co, b: si, c: -si, d: co))
    }
    public func beginPath() { cheminRect = nil }
    public func rect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) { cheminRect = (x, y, w, h) }
    /// découpe rectangulaire (le jeu ne découpe que des rectangles, sans rotation)
    public func clip() {
        guard let (x, y, w, h) = cheminRect else { return }
        let (ax, ay) = transfo.appliquer(x, y), (bx, by) = transfo.appliquer(x + w, y + h)
        var r = (x0: Int(min(ax, bx).rounded()), y0: Int(min(ay, by).rounded()), x1: Int(max(ax, bx).rounded()), y1: Int(max(ay, by).rounded()))
        if let d = decoupe { r = (max(r.x0, d.x0), max(r.y0, d.y0), min(r.x1, d.x1), min(r.y1, d.y1)) }
        decoupe = r
    }

    // ------------------------------------------------------------------ pixels
    private var limites: (x0: Int, y0: Int, x1: Int, y1: Int) {
        if let d = decoupe { return (max(0, d.x0), max(0, d.y0), min(width, d.x1), min(height, d.y1)) }
        return (0, 0, width, height)
    }

    /// mélange « source-over » d'une couleur (0…255) d'opacité a (0…1) dans le pixel i
    @inline(__always) private static func melanger(_ p: UnsafeMutableBufferPointer<UInt8>, _ i: Int, _ r: Float, _ g: Float, _ b: Float, _ a: Float) {
        if !(a > 0) { return }
        if a >= 1 {
            p[i] = UInt8(r + 0.5); p[i + 1] = UInt8(g + 0.5); p[i + 2] = UInt8(b + 0.5); p[i + 3] = 255
            return
        }
        let q = 1 - a
        if p[i + 3] == 255 {      // fond opaque : presque toujours le cas à l'écran
            p[i] = UInt8(r * a + Float(p[i]) * q + 0.5); p[i + 1] = UInt8(g * a + Float(p[i + 1]) * q + 0.5); p[i + 2] = UInt8(b * a + Float(p[i + 2]) * q + 0.5)
            return
        }
        let k = Float(p[i + 3]) / 255 * q, oa = a + k
        p[i] = UInt8(min(255, (r * a + Float(p[i]) * k) / oa + 0.5)); p[i + 1] = UInt8(min(255, (g * a + Float(p[i + 1]) * k) / oa + 0.5))
        p[i + 2] = UInt8(min(255, (b * a + Float(p[i + 2]) * k) / oa + 0.5)); p[i + 3] = UInt8(min(255, oa * 255 + 0.5))
    }

    public func fillRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) {
        if w == 0 || h == 0 || globalAlpha <= 0 { return }
        let ga = Float(globalAlpha) * couleur.a, r = couleur.r * 255, g = couleur.g * 255, b = couleur.b * 255
        let L = limites, W = width
        if transfo.simple {
            // rectangle aligné : couverture exacte des pixels partiellement recouverts (comme le navigateur)
            var (ax, ay) = transfo.appliquer(x, y), (bx, by) = transfo.appliquer(x + w, y + h)
            if ax > bx { swap(&ax, &bx) }
            if ay > by { swap(&ay, &by) }
            let px0 = max(L.x0, Int(floor(ax))), px1 = min(L.x1, Int(ceil(bx)))
            let py0 = max(L.y0, Int(floor(ay))), py1 = min(L.y1, Int(ceil(by)))
            if px0 >= px1 || py0 >= py1 { return }
            let entier = ax == ax.rounded() && ay == ay.rounded() && bx == bx.rounded() && by == by.rounded()
            pixels.withUnsafeMutableBufferPointer { p in
                if entier {
                    for py in py0..<py1 {
                        var i = (py * W + px0) * 4
                        for _ in px0..<px1 { Toile.melanger(p, i, r, g, b, ga); i += 4 }
                    }
                    return
                }
                for py in py0..<py1 {
                    let cy = Float(min(Double(py + 1), by) - max(Double(py), ay))
                    if cy <= 0 { continue }
                    var i = (py * W + px0) * 4
                    for px in px0..<px1 {
                        let cx = Float(min(Double(px + 1), bx) - max(Double(px), ax))
                        if cx > 0 {
                            var cov = cx * cy
                            if cov > 0.999 { cov = 1 }
                            Toile.melanger(p, i, r, g, b, ga * cov)
                        }
                        i += 4
                    }
                }
            }
        } else {
            // rectangle tourné : on teste le centre de chaque pixel
            let inv = transfo.inverse()
            let coins = [transfo.appliquer(x, y), transfo.appliquer(x + w, y), transfo.appliquer(x, y + h), transfo.appliquer(x + w, y + h)]
            let px0 = max(L.x0, Int(floor(coins.map { $0.0 }.min()!))), px1 = min(L.x1, Int(ceil(coins.map { $0.0 }.max()!)))
            let py0 = max(L.y0, Int(floor(coins.map { $0.1 }.min()!))), py1 = min(L.y1, Int(ceil(coins.map { $0.1 }.max()!)))
            if px0 >= px1 || py0 >= py1 { return }
            let (xa, xb) = (min(x, x + w), max(x, x + w)), (ya, yb) = (min(y, y + h), max(y, y + h))
            pixels.withUnsafeMutableBufferPointer { p in
                for py in py0..<py1 {
                    for px in px0..<px1 {
                        let (sx, sy) = inv.appliquer(Double(px) + 0.5, Double(py) + 0.5)
                        if sx >= xa && sx < xb && sy >= ya && sy < yb { Toile.melanger(p, (py * W + px) * 4, r, g, b, ga) }
                    }
                }
            }
        }
    }

    /// drawImage(source, dx, dy) ou drawImage(source, dx, dy, dw, dh), sans lissage
    public func drawImage(_ s: Toile, _ dx: Double, _ dy: Double, _ dw: Double? = nil, _ dh: Double? = nil) {
        let w = dw ?? Double(s.width), h = dh ?? Double(s.height)
        if w <= 0 || h <= 0 || globalAlpha <= 0 { return }
        let ga = Float(globalAlpha), L = limites
        let m = transfo.fois(Affine(a: w / Double(s.width), d: h / Double(s.height), e: dx, f: dy))   // source -> écran
        if m.simple && m.a == 1 && m.d == 1 { copier(s, m.e, m.f, ga, L); return }
        let inv = m.inverse()
        let coins = [m.appliquer(0, 0), m.appliquer(Double(s.width), 0), m.appliquer(0, Double(s.height)), m.appliquer(Double(s.width), Double(s.height))]
        let px0 = max(L.x0, Int(floor(coins.map { $0.0 }.min()! + 1e-9))), px1 = min(L.x1, Int(ceil(coins.map { $0.0 }.max()! - 1e-9)))
        let py0 = max(L.y0, Int(floor(coins.map { $0.1 }.min()! + 1e-9))), py1 = min(L.y1, Int(ceil(coins.map { $0.1 }.max()! - 1e-9)))
        if px0 >= px1 || py0 >= py1 { return }
        let sw = s.width, sh = s.height, W = width
        s.pixels.withUnsafeBufferPointer { src in
            pixels.withUnsafeMutableBufferPointer { p in
                for py in py0..<py1 {
                    for px in px0..<px1 {
                        let (fx, fy) = inv.appliquer(Double(px) + 0.5, Double(py) + 0.5)
                        if fx < 0 || fy < 0 { continue }
                        let ix = Int(fx), iy = Int(fy)
                        if ix >= sw || iy >= sh { continue }
                        let j = (iy * sw + ix) * 4
                        let sa = src[j + 3]
                        if sa == 0 { continue }
                        Toile.melanger(p, (py * W + px) * 4, Float(src[j]), Float(src[j + 1]), Float(src[j + 2]), Float(sa) / 255 * ga)
                    }
                }
            }
        }
    }
    /// image à sa taille, sans rotation ni miroir (le cas courant) : copie ligne par ligne
    private func copier(_ s: Toile, _ e: Double, _ f: Double, _ ga: Float, _ L: (x0: Int, y0: Int, x1: Int, y1: Int)) {
        let ox = Int(floor(0.5 - e)), oy = Int(floor(0.5 - f)), W = width, sw = s.width
        let px0 = max(L.x0, -ox), px1 = min(L.x1, sw - ox), py0 = max(L.y0, -oy), py1 = min(L.y1, s.height - oy)
        if px0 >= px1 || py0 >= py1 { return }
        s.pixels.withUnsafeBufferPointer { src in
            pixels.withUnsafeMutableBufferPointer { p in
                for py in py0..<py1 {
                    var j = ((py + oy) * sw + px0 + ox) * 4, i = (py * W + px0) * 4
                    for _ in px0..<px1 {
                        let sa = src[j + 3]
                        if sa == 255 && ga >= 1 {
                            p[i] = src[j]; p[i + 1] = src[j + 1]; p[i + 2] = src[j + 2]; p[i + 3] = 255
                        } else if sa != 0 {
                            Toile.melanger(p, i, Float(src[j]), Float(src[j + 1]), Float(src[j + 2]), Float(sa) / 255 * ga)
                        }
                        i += 4; j += 4
                    }
                }
            }
        }
    }

    /// putImageData : copie brute (sans transformation ni mélange)
    public func putImageData(_ data: [UInt8], _ w: Int, _ h: Int, _ x: Int = 0, _ y: Int = 0) {
        for j in 0..<h {
            let ty = y + j
            if ty < 0 || ty >= height { continue }
            for i in 0..<w {
                let tx = x + i
                if tx < 0 || tx >= width { continue }
                let a = (j * w + i) * 4, b = (ty * width + tx) * 4
                pixels[b] = data[a]; pixels[b + 1] = data[a + 1]; pixels[b + 2] = data[a + 2]; pixels[b + 3] = data[a + 3]
            }
        }
    }

    /// efface tout (pixels transparents)
    public func effacer() { pixels.withUnsafeMutableBufferPointer { p in p.update(repeating: 0) } }

    /// couleur d'un pixel (tests)
    public func pixel(_ x: Int, _ y: Int) -> (UInt8, UInt8, UInt8, UInt8) {
        let i = (y * width + x) * 4
        return (pixels[i], pixels[i + 1], pixels[i + 2], pixels[i + 3])
    }
}
