import Foundation

// jeu.js, 4e partie : tutoriel, dons, outils de dessin des menus, dessin du monde, obscurité, HUD, bannière.

// ------------------------------------------------------------------ tutoriel
// Oscar, un crâne bavard, explique le jeu en trois gestes. On peut passer à tout moment.
let TUTO: [(fr: String, en: String)] = [
    ("SALUT ! MOI C'EST OSCAR, CRÂNE ET GUIDE. GLISSE TON POUCE N'IMPORTE OÙ POUR BOUGER.", "HI! I'M OSCAR, A SKULL AND YOUR GUIDE. SLIDE YOUR THUMB ANYWHERE TO MOVE."),
    ("UN SQUELETTE ! ARRÊTE DE BOUGER : À L'ARRÊT, TU LANCES TES DAGUES TOUT SEUL.", "A SKELETON! STOP MOVING: WHEN YOU STAND STILL, YOU THROW DAGGERS BY YOURSELF."),
    ("BRAVO ! SES ÂMES FILENT VERS TOI. ASSEZ D'ÂMES = UN NIVEAU = UN DON.", "NICE! ITS SOULS FLY TO YOU. ENOUGH SOULS = A LEVEL = A SKILL."),
    ("LA PORTE EST OUVERTE, FILE ! ET NE MEURS PAS TROP VITE, J'AI HORREUR DES ADIEUX.", "THE DOOR IS OPEN, GO! AND DON'T DIE TOO FAST, I HATE GOODBYES."),
]
func lancerTuto() { nouvellePartie(ModePartie(tuto: true)) }

func finTuto() {
    sauve.tuto = true; sauver()
    lancerMonde(0)
}

func etapeTuto(_ n: Int) { G.tuto!.etape = n; G.tuto!.t = 0; SFX.jouer("ui") }
func majTuto(_ dt: Double) {
    guard G.tuto != nil else { return }
    let h = G.heros!
    G.tuto!.t += dt
    let T = G.tuto!
    if T.etape == 0 {
        if h.bouge { G.tuto!.dist += h.vit * dt }
        if G.tuto!.dist > 70 && T.t > 1.2 {
            etapeTuto(1)
            // le squelette arrive loin du héros, pour qu'il ait le temps de comprendre
            let e = creerEnnemi("squelette", Double(ARW) / 2, h.y > Double(ARH) / 2 ? 50 : Double(ARH) - 40)
            e.pv = 40; e.pvMax = 40; e.vit = 7; e.contact = 3; e.xp = besoinXp(1)
            G.ennemis.append(e); G.apparus = true
            SFX.jouer("apparition")
        }
    } else if T.etape == 1 {
        if G.nettoyee { etapeTuto(2) }
    } else if T.etape == 2 {
        if G.partie!.niveau > 1 && G.partie!.enAttente == 0 && G.scene == "jeu" { etapeTuto(3) }
    }
}
func dessinerTuto() {
    guard let T = G.tuto, G.scene == "jeu" else { return }
    let msg = L(TUTO[T.etape].fr, TUTO[T.etape].en)
    let w = Double(min(LW - 8, 156)), x = Math.floor((Double(LW) - w) / 2)
    let lignes = couper(msg, Int(w) - 30)
    let h = Double(8 + lignes.count * 9 + 14)
    // dernière étape : la porte doit rester visible, la bulle se met loin du héros
    let y = T.etape < 3 ? Double(ST + HUDH + 3) : (G.heros.y > Double(ARH) / 2 ? OY + 30 : OY + Double(ARH) - h - 8)
    let ecrit = Int(Math.floor(T.t * 45)), parle = ecrit < msg.count
    avec(0, {
        panneau(x, y, w, h, "#e3b44c", "#14101f")
        // Oscar claque des dents quand il parle
        let saut = parle ? Double(Int(Math.floor(G.t * 14)) % 2) : flotte(3, 1)
        panneau(x + 4, y + 4, 21, 18, "#3b3358", "#07050c")
        ctx.drawImage(sp("crane3").n, x + 7, y + 7 + saut)
        var reste = ecrit
        for (k, l) in lignes.enumerated() {
            if reste > 0 { texte(ctx, String(l.prefix(reste)), x + 29, y + 5 + Double(k * 9), "#f2eefc", 1, "g", nil) }
            reste -= l.count + 1
        }
        bouton(L("PASSER", "SKIP"), x + w - 46, y + h - 15, 42, 12, "sombre", finTuto)
    }, T.t)
}

func ouvrirDon() {
    tirerOffres()
    G.scene = "don"
    inp.actif = false
    SFX.jouer("niveau")
}
func choisirDon(_ d: Don) {
    let p = G.partie!
    d.f(G.heros)
    if p.dons[d.id] == nil { p.donsOrdre.append(d.id) }
    p.dons[d.id] = (p.dons[d.id] ?? 0) + 1
    p.enAttente -= 1
    G.donRare = 0
    if d.rare == 3 {
        p.fusions += 1; compter("fusions")
        toast("FUSION : " + nomDon(d)); G.flashL = 0.3
        etincelles(G.heros.x, G.heros.y - 6, "#ffd27a", 30, 90)
    }
    SFX.jouer(d.id == "soin" ? "soin" : (d.rare == 3 ? "niveau" : "choix"))
    if p.enAttente > 0 { tirerOffres(); plusTard(0.2) { SFX.jouer("niveau") } }
    else { G.scene = "jeu"; G.donDepart = false }
}

// ------------------------------------------------------------------ animations des menus
func easeOutBack(_ x: Double) -> Double { let c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * Math.pow(x - 1, 3) + c1 * Math.pow(x - 1, 2) }
/// Entrée d'un élément de menu : arrive avec un petit rebond, les éléments les uns après les autres.
func entree(_ i: Int, _ t0: Double) -> (d: Double, a: Double) {
    let t = t0 - Double(i) * 0.07, k = Math.max(0, Math.min(1, t / 0.42))
    return (Math.round((1 - easeOutBack(k)) * 34), Math.max(0, Math.min(1, t / 0.12)))
}
func avec(_ i: Int, _ fn: () -> Void, _ t0: Double? = nil, _ axe: String = "y", _ sens: Double = 1) {
    let e = entree(i, t0 ?? G.sceneT)
    if e.a <= 0 { return }
    ctx.save()
    ctx.globalAlpha = e.a
    if axe == "y" { ctx.translate(0, e.d * sens) } else { ctx.translate(e.d * sens * 2, 0) }
    fn()
    ctx.restore()
}
func appuye(_ cle: String) -> Bool { if let a = G.appui { return a.cle == cle && G.t - a.t < 0.16 }; return false }
func flotte(_ vit: Double = 2.5, _ amp: Double = 1.5, _ ph: Double = 0) -> Double { Math.round(Math.sin(G.t * vit + ph) * amp) }

func bouton(_ label: String, _ x: Double, _ y0: Double, _ w: Double, _ h: Double, _ style: String, _ fn: @escaping () -> Void, _ sc: Int = 1, _ vivant: Bool = false) {
    let cle = String(label.split(separator: " ").first ?? "") + "|" + chaine(x) + "|" + chaine(w)
    let st: (fond: String, bord: String, haut: String, bas: String, txt: String) = style == "or"
        ? ("#8e1b2a", "#e3b44c", "#b3263a", "#5a0f1a", "#fff6e0")
        : ("#1f1830", "#3b3358", "#2e2848", "#120e1c", "#f2eefc")
    let bas = appuye(cle)
    var y = y0
    if bas { y += 1 }
    var bord = st.bord
    if vivant { let k = (Math.sin(G.t * 3) + 1) / 2; bord = k > 0.7 ? "#ffe08a" : (k > 0.35 ? "#f0c860" : st.bord) }
    if bas { bord = "#ffffff" }
    ctx.fillStyle = "#07050c"; ctx.fillRect(x - 1, y - 1, w + 2, h + 2)
    ctx.fillStyle = bord; ctx.fillRect(x, y, w, h)
    ctx.fillStyle = bas ? st.haut : st.fond; ctx.fillRect(x + 1, y + 1, w - 2, h - 2)
    ctx.fillStyle = bas ? st.bas : st.haut; ctx.fillRect(x + 1, y + 1, w - 2, 1)
    if !bas { ctx.fillStyle = st.bas; ctx.fillRect(x + 1, y + h - 3, w - 2, 2) }
    texte(ctx, label, x + w / 2, y + Math.floor((h - 7 * Double(sc)) / 2) - (sc > 1 ? 1 : 0) + (bas ? 1 : 0), st.txt, sc, "c")
    if vivant {
        // petites lueurs qui font le tour du bouton
        let per = 2 * (w + h)
        let a0 = ctx.globalAlpha
        for k in 0..<3 {
            for q in 0..<3 {
                var p = ((G.t * 46 + Double(k) * per / 3 - Double(q) * 2).truncatingRemainder(dividingBy: per) + per).truncatingRemainder(dividingBy: per)
                var px: Double, py: Double
                if p < w { px = x + p; py = y - 1 }
                else { p -= w; if p < h { px = x + w; py = y + p } else { p -= h; if p < w { px = x + w - p; py = y + h } else { p -= w; px = x - 1; py = y + h - p } } }
                ctx.globalAlpha = a0 * (1 - Double(q) * 0.35)
                ctx.fillStyle = "#fff6c8"; ctx.fillRect(Math.round(px), Math.round(py), 1, 1)
            }
        }
        ctx.globalAlpha = a0
    }
    G.ui.append(ZoneUi(x: x, y: y0, w: w, h: h, fn: fn, cle: cle))
}

func panneau(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ bord: String = "#3b3358", _ fond: String = "#14101f") {
    ctx.fillStyle = "#07050c"; ctx.fillRect(x - 1, y - 1, w + 2, h + 2)
    ctx.fillStyle = bord; ctx.fillRect(x, y, w, h)
    ctx.fillStyle = fond; ctx.fillRect(x + 1, y + 1, w - 2, h - 2)
}

func dessinerSprite(_ sp: Sprite, _ x: Double, _ y: Double, _ face: Double, _ blanc: Bool, _ alpha: Double = 1, _ ech: Double = 1) {
    ctx.globalAlpha = alpha
    let img = blanc ? (face < 0 ? sp.bf : sp.bn) : (face < 0 ? sp.f : sp.n)
    if ech == 1 { ctx.drawImage(img, Math.round(x), Math.round(y)) }
    else { ctx.drawImage(img, Math.round(x), Math.round(y), Double(img.width) * ech, Double(img.height) * ech) }
    ctx.globalAlpha = 1
}
/// trait en pixels, un peu tremblé (éclairs)
func lignePix(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ col: String, _ a: Double = 1) {
    ctx.globalAlpha = a; ctx.fillStyle = col
    let n = Int(Math.max(1, Math.round(Math.hypot(x1 - x0, y1 - y0) / 2)))
    var ox = 0.0, oy = 0.0
    for i in 0...n {
        let t = Double(i) / Double(n)
        if i % 4 == 0 { let k = Math.sin(t * Math.PI) * 4; ox = (Math.random() - 0.5) * k; oy = (Math.random() - 0.5) * k }
        ctx.fillRect(Math.round(x0 + (x1 - x0) * t + ox), Math.round(y0 + (y1 - y0) * t + oy), 1, 1)
    }
    ctx.globalAlpha = 1
}

func spriteDe(_ e: Ennemi) -> Sprite {
    let s = CHAPITRES[G.partie!.ch].suff
    let ailes = Int(Math.floor(e.anim * 9)) % 2 != 0
    switch e.type {
    case "squelette": return sp("squelette" + (s == "C" ? "C" : "A"))
    case "chauve": return sp((ailes ? "chauve2" : "chauve") + s)
    case "fantome": return sp("fantome" + (s == "C" ? "C" : "B"))
    case "chevalier": return sp("chevalier")
    case "archer": return sp("archer" + (s == "C" ? "C" : "A"))
    case "gargouille": return sp("gargouille")
    case "crane": return sp("craneVol")
    case "cranePetit": return sp("craneVolP")
    case "nyctale": return ailes ? sp("bossNyctale2") : sp("bossNyctale")
    case "gardien": return sp("bossGardien")
    case "comte": return sp("comte")
    case "roi": return sp("bossRoi")
    default: return BOSS_NOUVEAUX.contains(e.type) ? spriteBoss2(e) : (sprite2(e) ?? sp("squeletteA"))
    }
}

func ombre(_ x: Double, _ y: Double, _ w: Double) {
    ctx.fillStyle = "#000"
    ctx.globalAlpha = 0.35; ctx.fillRect(Math.round(x - w / 2 + 1), Math.round(y), w - 2, 1); ctx.fillRect(Math.round(x - w / 2), Math.round(y + 1), w, 1)
    ctx.globalAlpha = 0.22; ctx.fillRect(Math.round(x - w / 2 + 1), Math.round(y + 2), w - 2, 1)
    ctx.globalAlpha = 1
}

func barre(_ x0: Double, _ y0: Double, _ w: Double, _ frac: Double, _ col: String) {
    let x = Math.round(x0), y = Math.round(y0)
    ctx.fillStyle = "#07050c"; ctx.fillRect(x - 1, y - 1, w + 2, 4)
    ctx.fillStyle = "#3a1a22"; ctx.fillRect(x, y, w, 2)
    let f = Math.max(0, Math.round(w * Math.max(0, Math.min(1, frac))))
    ctx.fillStyle = col; ctx.fillRect(x, y, f, 2)
    ctx.fillStyle = "#ffffff"; ctx.globalAlpha = 0.35; ctx.fillRect(x, y, f, 1); ctx.globalAlpha = 1
}

func flamme(_ x: Double, _ y: Double, _ grande: Bool) {
    let f = Int(Math.floor(G.t * 12 + x)) % 3
    ctx.globalAlpha = 0.12; ctx.drawImage(spT("orbeOrHalo"), x - 4, y - 4); ctx.drawImage(spT("orbeOrHalo"), x - 4, y - 3)
    ctx.globalAlpha = 1
    ctx.fillStyle = "#ffb347"; ctx.fillRect(x - 1, y - 1 - (grande ? 1 : 0), 3, grande ? 4 : 3)
    ctx.fillStyle = "#ffe08a"; ctx.fillRect(x, y - 3 + (f == 1 ? 1 : 0), 1, 3)
    ctx.fillStyle = "#ff7a2a"; ctx.fillRect(x + (f == 2 ? 1 : -1), y + 1, 1, 1)
}

func dessinerDecorVivant() {
    let C = CHAPITRES[G.partie!.ch], mx = OX + Double(ARW) / 2
    for l in G.lumieres {
        let x = OX + l.x, y = OY + l.y
        if l.type == "bougie" {
            ctx.fillStyle = "#e9e2c8"; ctx.fillRect(x - 1, y + 2, 3, 6)
            ctx.fillStyle = "#b8ae8e"; ctx.fillRect(x + 1, y + 2, 1, 6)
            ctx.fillStyle = "#8a6a2a"; ctx.fillRect(x - 2, y + 8, 5, 1)
            flamme(x, y, false)
        } else {
            ctx.fillStyle = "#3a2414"; ctx.fillRect(x - 1, y + 3, 3, 6)
            ctx.fillStyle = "#5a3a20"; ctx.fillRect(x - 2, y + 2, 5, 2)
            flamme(x, y, true)
        }
    }
    // grille de la porte
    let lever = Math.floor(G.porteT * 26)
    let bas = OY - lever, haut = OY - 22
    if bas > haut {
        ctx.fillStyle = C.grille
        var i = -8.0
        while i <= 8 { ctx.fillRect(mx + i, haut, 1, bas - haut); i += 3 }
        ctx.fillRect(mx - 9, bas - 2, 19, 1)
        if !G.nettoyee { ctx.fillStyle = "#5a1020"; ctx.fillRect(mx - 3, OY - 12, 6, 5); ctx.fillStyle = "#c23040"; ctx.fillRect(mx - 2, OY - 11, 4, 3) }
    }
    if G.nettoyee {
        // la lumière remplit l'ouverture de la porte (même arche que le cadre) et déborde un peu sur le sol
        let pulse = 0.8 + 0.2 * Math.sin(G.t * 4)
        ctx.globalAlpha = 0.38 * pulse
        arche(ctx, mx, OY - 24, 22, 24) { _, _, d in d(9) ? C.accent : nil }
        ctx.fillStyle = C.accent
        for j in 0..<10 {
            ctx.globalAlpha = (0.2 - Double(j) * 0.019) * pulse
            let e = Double(j / 2)
            ctx.fillRect(mx - 9 - e, OY + Double(j), 19 + e * 2, 1)
        }
        ctx.globalAlpha = 1
        let fy = OY + 6 + Math.round(Math.sin(G.t * 6) * 2)
        ctx.fillStyle = C.accent
        ctx.fillRect(mx, fy, 1, 1); ctx.fillRect(mx - 1, fy + 1, 3, 1); ctx.fillRect(mx - 2, fy + 2, 5, 1); ctx.fillRect(mx, fy + 3, 1, 3)
    }
}

func dessinerAutel() {
    let ax = OX + Double(ARW) / 2, ay = OY + autelY()
    ctx.fillStyle = "#000"; ctx.globalAlpha = 0.3; ctx.fillRect(ax - 12, ay + 5, 25, 3); ctx.globalAlpha = 1
    ctx.fillStyle = "#4a4458"; ctx.fillRect(ax - 10, ay - 4, 21, 9)
    ctx.fillStyle = "#7a7290"; ctx.fillRect(ax - 11, ay - 7, 23, 4)
    ctx.fillStyle = "#9a94b0"; ctx.fillRect(ax - 11, ay - 7, 23, 1)
    ctx.fillStyle = "#2e2a3a"; ctx.fillRect(ax - 10, ay + 4, 21, 1)
    ctx.globalAlpha = 0.55 + 0.35 * Math.sin(G.t * 3); ctx.fillStyle = "#7fffb0"
    ctx.fillRect(ax, ay - 2, 1, 5); ctx.fillRect(ax - 2, ay - 1, 5, 1)
    ctx.globalAlpha = 1
    ctx.fillStyle = "#e9e2c8"; ctx.fillRect(ax - 9, ay - 12, 2, 5); ctx.fillRect(ax + 8, ay - 12, 2, 5)
    flamme(ax - 8, ay - 14, false); flamme(ax + 9, ay - 14, false)
    if !(G.sanctuaire?.pris ?? true) { ctx.drawImage(sp("crane3").n, ax - 7, ay - 32 + Math.round(Math.sin(G.t * 2.5) * 2)) }
}

func dessinerMonde() {
    let h = G.heros!, C = CHAPITRES[G.partie!.ch]
    var sx = 0.0, sy = 0.0
    if G.secousse > 0 { sx = Math.round((Math.random() - 0.5) * 4); sy = Math.round((Math.random() - 0.5) * 4) }
    ctx.save(); ctx.translate(sx, sy)
    ctx.drawImage(decorCnv, 0, 0)
    dessinerDecorVivant()
    if G.sanctuaire != nil { dessinerAutel() }
    dessinerAttaquesSol()
    dessinerSpecial()
    // âmes au sol
    for a in G.ames {
        let x = OX + a.x, y = OY + a.y - (G.nettoyee ? 0 : Math.round(Math.sin(a.t * 4) * 1.5))
        ctx.globalAlpha = 0.6; ctx.drawImage(spT("ameHalo"), Math.round(x - 5), Math.round(y - 5)); ctx.globalAlpha = 1
        ctx.drawImage(sp("ame").n, Math.round(x - 1), Math.round(y - 1))
    }
    // cœurs
    for c in G.coeurs {
        if c.t > 9 && Int(Math.floor(c.t * 8)) % 2 != 0 { continue }
        ctx.drawImage(sp("coeur").n, Math.round(OX + c.x - 3), Math.round(OY + c.y - 4 - Math.abs(Math.sin(c.t * 3)) * 2))
    }
    // ombres des lames qui vont tomber
    for c in G.chutes where c.t > 0 {
        let k = 1 - c.t / 0.45, w = Math.round(4 + 6 * k)
        ctx.globalAlpha = 0.25 + 0.35 * k; ctx.fillStyle = "#000"
        ctx.fillRect(Math.round(OX + c.x - w / 2), Math.round(OY + c.y), w, 2)
        ctx.globalAlpha = 1
    }
    // cercles d'apparition et visées
    for e in G.ennemis {
        if e.apparition > 0 {
            let r = (e.boss ? 16 : 7) * (1 - e.apparition / (e.boss ? 1.2 : 0.7) * 0.5)
            ctx.globalAlpha = 0.5 + 0.3 * Math.sin(G.t * 20)
            disquePix(ctx, OX + e.x, OY + e.y, r, C.accent, 0.6, r - 1.2)
            ctx.globalAlpha = 1
        }
        if e.mode == "vise" && ["archer", "chevalier", "nyctale", "gardien", "roi", "chauve", "crane"].contains(e.type) {
            ctx.fillStyle = "#ff3b3b"
            ctx.globalAlpha = 0.5 + 0.5 * Math.sin(G.t * 30)
            var k = 6.0
            while k < 70 { ctx.fillRect(Math.round(OX + e.x + Math.cos(e.ang) * k), Math.round(OY + e.y - 3 + Math.sin(e.ang) * k), 1, 1); k += 4 }
            ctx.globalAlpha = 1
        }
    }
    dessinerPieges(false)
    // entités triées par profondeur (tri stable comme Array.sort du JS)
    var ents: [(e: Ennemi?, y: Double)] = G.ennemis.filter { $0.apparition <= 0 }.map { ($0, $0.y) }
    ents.append((nil, h.y))
    ents = ents.enumerated().sorted { $0.element.y != $1.element.y ? $0.element.y < $1.element.y : $0.offset < $1.offset }.map { $0.element }
    for (eo, _) in ents {
        guard let e = eo else {
            ombre(OX + h.x, OY + h.y + 3, 12)
            if h.inv > 0 && h.garde <= 0 && Int(Math.floor(h.inv * 14)) % 2 != 0 { continue }
            let s = h.bouge && Int(Math.floor(h.marche * 7)) % 2 != 0 ? sp("heros2") : sp("heros")
            if h.s.reflet > 0 { let q = posReflet(); dessinerSprite(s, OX + q.x - 7, OY + q.y - 14, -h.face, true, 0.28 + 0.1 * Math.sin(G.t * 5)) }
            if h.s.elan > 0 && h.course > 0.7 { for k in 1..<4 { dessinerSprite(s, OX + h.x - 7 - h.allureX * 0.03 * Double(k), OY + h.y - 14 - h.allureY * 0.03 * Double(k), h.face, true, 0.2 - Double(k) * 0.05) } }
            dessinerSprite(s, OX + h.x - 7, OY + h.y - 14 + (h.bouge ? 0 : Math.round(Math.sin(G.t * 3) * 0.6)), h.face, false)
            if h.dansEau {
                // le bas du corps disparaît sous l'eau
                ctx.globalAlpha = 0.6; ctx.fillStyle = "#2a7a86"; ctx.fillRect(Math.round(OX + h.x - 6), Math.round(OY + h.y - 1), 12, 4); ctx.globalAlpha = 1
                ctx.fillStyle = "#bff4ee"; ctx.fillRect(Math.round(OX + h.x - 7 + Math.sin(G.t * 5)), Math.round(OY + h.y - 1), 14, 1)
            }
            continue
        }
        if e.type == "comte" { dessinerComte(e); continue }
        if BOSS_NOUVEAUX.contains(e.type) { dessinerHaloBoss2(e) }
        let s = spriteDe(e), ech = e.echelle
        let fl = e.vol ? (6 + Math.round(Math.sin(e.anim * 5) * 1.5)) * ech : 0
        if !e.plonge { ombre(OX + e.x, OY + e.y + e.r - 2, Math.max(8, Math.min(40, Math.round(Double(s.w) * ech * 0.7)))) }
        let sx2 = OX + e.x - Double(s.w) * ech / 2, sy2 = OY + e.y + e.r - Double(s.h) * ech - fl
        let alpha = e.alpha * (e.boss && e.mode == "intro" ? Math.min(1, e.t + 0.1) : 1)
        if e.elite {
            // contour de la couleur de l'affixe
            let ca = affixeDe(e).col
            for (ox, oy) in [(-1.0, 0.0), (1, 0), (0, -1), (0, 1)] { dessinerSprite(s, sx2 + ox, sy2 + oy, e.face, true, 0.5 * alpha, ech) }
            if Math.random() < 0.06 { G.parts.append(Part(x: e.x + (Math.random() - 0.5) * 10, y: centreY(e) - 4, vx: 0, vy: -12, t: 0.5, col: ca, g: 0)) }
        }
        dessinerSprite(s, sx2, sy2, e.face, false, alpha, ech)
        if e.flash > 0 { dessinerSprite(s, sx2, sy2, e.face, true, (e.boss ? (e.type == "lune" ? 0.22 : 0.45) : 0.85) * e.alpha, ech) }
        else if e.gel > 0 { dessinerSprite(s, sx2, sy2, e.face, true, 0.22 * e.alpha, ech) }
        if !e.boss && e.pv < e.pvMax { barre(OX + e.x - 5, sy2 - 4, 10, e.pv / e.pvMax, e.elite ? affixeDe(e).col : "#e0303f") }
        dessinerDetail2(e)
    }
    dessinerPieges(true)
    dessinerAttaquesDessus()
    // compagnons
    for a in G.allies {
        let s = a.oscar ? sp("craneAmi") : (Int(Math.floor(a.anim * 9)) % 2 != 0 ? sp("chauveAmi2") : sp("chauveAmi"))
        ctx.drawImage(s.n, Math.round(OX + a.x - Double(s.w) / 2), Math.round(OY + a.y - Double(s.h) / 2 + (a.oscar ? Math.sin(a.anim * 3) * 1.5 : 0)))
    }
    // bouclier de sang prêt
    if h.s.bouclier != 0 && h.bouclierT <= 0 {
        let b = spT("bouclierAura")
        ctx.globalAlpha = 0.55 + 0.3 * Math.sin(G.t * 4)
        ctx.drawImage(b, Math.round(OX + h.x - Double(b.width) / 2), Math.round(OY + h.y - 6 - Double(b.height) / 2))
        ctx.globalAlpha = 1
    }
    // concentration : l'air vibre autour du héros immobile
    if h.s.concentration != 0 && h.immobile > 0.4 && Math.random() < 0.35 { G.parts.append(Part(x: h.x + (Math.random() - 0.5) * 12, y: h.y - Math.random() * 8, vx: 0, vy: -18, t: 0.5, col: "#e06aff", g: 0)) }
    // tirs du héros
    for t in G.tirs {
        let x = Math.round(OX + t.x), y = Math.round(OY + t.y)
        if t.sorte == "os" { ctx.save(); ctx.translate(x, y); ctx.rotate(t.rot); ctx.drawImage(sp("os").n, -2, -1); ctx.restore(); continue }
        if t.sorte == "mini" {
            ctx.globalAlpha = 0.4; ctx.fillStyle = "#bfe0ff"
            ctx.fillRect(Math.round(x - Math.cos(t.a) * 3), Math.round(y - Math.sin(t.a) * 3), 1, 1)
            ctx.globalAlpha = 1; ctx.fillStyle = t.crit ? "#ffd27a" : "#ffffff"; ctx.fillRect(x, y, 2, 2)
            continue
        }
        if t.sorte == "orbe" {
            // l'orbe lunaire laisse une petite traîne
            for k in 1..<4 { poserDisque(OX + t.x - Math.cos(t.a) * Double(k) * 3.5, OY + t.y - Math.sin(t.a) * Double(k) * 3.5, 3.4 - Double(k) * 0.7, "#b9a0ff", 0.35 - Double(k) * 0.08) }
            let o = sp("orbeLune")
            ctx.drawImage(t.crit ? o.bn : o.n, Math.round(OX + t.x - Double(o.w) / 2), Math.round(OY + t.y - Double(o.h) / 2)); continue
        }
        ctx.save()
        ctx.translate(x, y)
        ctx.rotate(t.a + Math.PI / 2)
        if t.sorte == "faux" {
            let o = sp("arcFaux"), k = 1 + (0.27 - Math.min(0.27, t.vie)) * 1.6
            ctx.globalAlpha = Math.min(1, t.vie * 9); ctx.scale(k * 1.5, k * 1.2)
            ctx.drawImage(t.crit ? o.bn : o.n, -Double(o.w) / 2, -Double(o.h) / 2)
        } else if t.sorte == "arbalete" {
            let o = sp("carreau")
            ctx.globalAlpha = 0.3; ctx.fillStyle = "#dfe6ff"; ctx.fillRect(-1, 5, 2, 14); ctx.globalAlpha = 1
            ctx.drawImage(t.crit ? o.bn : o.n, -Double(o.w / 2), -Double(o.h / 2))
        } else {
            if t.boom { ctx.rotate(G.t * 22) }
            ctx.globalAlpha = 0.25; ctx.fillStyle = "#dfe6ff"; if !t.boom { ctx.fillRect(0, 3, 1, 8) }; ctx.globalAlpha = 1
            ctx.drawImage(t.crit ? sp("dague").bn : sp("dague").n, -1, -3)
        }
        ctx.restore()
        ctx.globalAlpha = 1
    }
    // lames orbitales
    if h.s.orbes > 0 {
        for i in 0..<h.s.orbes {
            let a = G.orbA + Double(i) * Math.PI * 2 / Double(h.s.orbes)
            for k in 1..<5 {
                let b = a - Double(k) * 0.16
                ctx.globalAlpha = 0.4 - Double(k) * 0.08; ctx.fillStyle = "#7fffb0"
                ctx.fillRect(Math.round(OX + h.x + Math.cos(b) * 16), Math.round(OY + h.y - 5 + Math.sin(b) * 16), 1, 1)
            }
            ctx.globalAlpha = 1
            ctx.drawImage(sp("lame").n, Math.round(OX + h.x + Math.cos(a) * 16 - 1), Math.round(OY + h.y - 5 + Math.sin(a) * 16 - 1))
        }
    }
    // lames qui tombent du ciel (pointe en bas)
    for c in G.chutes where c.t > 0 {
        ctx.save(); ctx.translate(Math.round(OX + c.x), Math.round(OY + c.y - 4 - c.t * 160)); ctx.scale(1, -1)
        ctx.drawImage(sp("dague").n, -1, -3); ctx.restore()
    }
    // éclairs et explosions
    for z in G.eclairs { lignePix(OX + z.x1, OY + z.y1, OX + z.x2, OY + z.y2, "#fff6a0", Math.min(1, z.t / 0.12)) }
    for x in G.explosions { let k = 1 - x.t / 0.3; disquePix(ctx, OX + x.x, OY + x.y, 6 + 18 * k, "#ffb347", 0.55 * (1 - k), 3 + 16 * k) }
    // tirs ennemis
    for b in G.tirsE {
        let x = Math.round(OX + b.x), y = Math.round(OY + b.y)
        if b.sorte == "os" {
            ctx.save(); ctx.translate(x, y); ctx.rotate(b.rot)
            ctx.drawImage(G.partie!.ch == 2 ? sp("osC").n : sp("os").n, -2, -1); ctx.restore()
        } else if b.sorte == "nuee" { dessinerChauveNuee(b, x, y) }
        else if b.sorte == "sang" { dessinerSang(b, x, y) }
        else if b.sorte == "fleche" {
            ctx.save(); ctx.translate(x, y); ctx.rotate(Math.atan2(b.vy, b.vx))
            ctx.fillStyle = "#8a5a2a"; ctx.fillRect(-5, 0, 6, 1)
            ctx.fillStyle = "#dfe6ff"; ctx.fillRect(1, -1, 2, 3)
            ctx.fillStyle = "#c23040"; ctx.fillRect(-6, -1, 1, 3)
            ctx.restore()
        } else if ["petale", "note", "eclat", "toile", "goutte", "spore", "lameLune"].contains(b.sorte) { dessinerTirE2(b) } else {
            let k = b.sorte == "orbeV" ? "Vert" : (b.sorte == "orbeO" ? "Or" : "Rouge")
            ctx.drawImage(spT("orbe" + k + "Halo"), x - 5, y - 5)
            ctx.drawImage(spT("orbe" + k), x - 3, y - 3)
            ctx.fillStyle = "#ffffff"; ctx.fillRect(x - 1, y - 1, 1, 1)
        }
    }
    // particules
    for q in G.parts { ctx.globalAlpha = Math.min(1, q.t * 4); ctx.fillStyle = q.col; ctx.fillRect(Math.round(OX + q.x), Math.round(OY + q.y), 1, 1) }
    ctx.globalAlpha = 1
    dessinerPouvoirs()
    // barre de vie du héros
    barre(OX + h.x - 8, OY + h.y - 20, 16, h.pv / h.pvMax, "#4ccf6a")
    mini(ctx, Math.ceil(h.pv), OX + h.x, OY + h.y - 26, "#c8ffd2")
    for n in G.nombres {
        ctx.globalAlpha = Math.min(1, n.t * 3)
        if n.mot { texte(ctx, n.txt, OX + n.x, OY + n.y - 3, n.col, 1, "c") } else { mini(ctx, n.txt, OX + n.x, OY + n.y, n.col) }
    }
    ctx.globalAlpha = 1
    ctx.restore()
    dessinerAmbiance()
    dessinerTeinteComte()
    if C.obscur || G.nuitT > 0 || G.partie!.pactes.contains("nuit") { dessinerObscurite() }
    // vie basse : le bord de l'écran bat comme un cœur
    if h.pv > 0 && h.pv < h.pvMax * 0.3 && G.scene == "jeu" {
        let a = 0.16 + 0.14 * Math.max(0, Math.sin(G.t * 6)), lw = Double(LW), lh = Double(LH)
        ctx.fillStyle = "#c0101f"
        for k in 0..<4 { let d = Double(k) * 3; ctx.globalAlpha = a * (1 - Double(k) * 0.24); ctx.fillRect(d, d, 3, lh - d * 2); ctx.fillRect(lw - d - 3, d, 3, lh - d * 2); ctx.fillRect(d + 3, lh - d - 3, lw - d * 2 - 6, 3) }
        ctx.globalAlpha = 1
    }
}

/// tirs ennemis des nouveaux mondes
func dessinerTirE2(_ b: TirE) {
    let x = Math.round(OX + b.x), y = Math.round(OY + b.y), a = Math.atan2(b.vy, b.vx)
    if b.retard > 0 { poserDisque(x, y, 4, "#ffffff", 0.3, 2.6) }
    switch b.sorte {
    case "goutte":
        poserDisque(x, y, 4.5, "#58e0d0", 0.3); poserDisque(x, y, 2.6, "#7ff0e4", 1)
        ctx.fillStyle = "#ffffff"; ctx.fillRect(x - 1, y - 1, 1, 1)
        ctx.globalAlpha = 0.5; ctx.fillStyle = "#58e0d0"; ctx.fillRect(Math.round(x - Math.cos(a) * 4), Math.round(y - Math.sin(a) * 4), 1, 1); ctx.globalAlpha = 1
    case "spore":
        poserDisque(x, y, 5, "#b86ad0", 0.28); poserDisque(x, y, 2.6, "#d49af0", 1)
        ctx.fillStyle = "#ffffff"; ctx.fillRect(x, y - 1, 1, 1)
    case "note":
        let s = sp("note")
        poserDisque(x, y, 5, "#ffd86a", 0.25)
        ctx.drawImage(s.n, Math.round(x - Double(s.w) / 2), Math.round(y - Double(s.h) / 2) + flotte(9, 1, b.x))
    case "lameLune":
        let s = sp("croissantTir")
        poserDisque(x, y, 7, "#b9a0ff", 0.25)
        ctx.save(); ctx.translate(x, y); ctx.rotate(a); ctx.drawImage(s.n, -Double(s.w) / 2, -Double(s.h) / 2); ctx.restore()
    default:
        let s = sp(b.sorte)
        poserDisque(x, y, 4.5, b.sorte == "petale" ? "#ff5fa2" : (b.sorte == "eclat" ? "#b9a0ff" : "#ffffff"), 0.28)
        ctx.save(); ctx.translate(x, y); ctx.rotate(b.sorte == "petale" ? a + Math.sin(G.t * 8 + b.x) * 0.5 : a); ctx.drawImage(s.n, -Double(s.w) / 2, -Double(s.h) / 2); ctx.restore()
    }
}

let BAYER: [Float] = [0, 0.5, 0.75, 0.25]
func dessinerObscurite() {
    guard var v = noirV else { return }
    let gw = noirCnv.width, gh = noirCnv.height, h = G.heros!
    for i in 0..<v.count { v[i] = 1 }
    func ajout(_ lx: Double, _ ly: Double, _ r: Double) {
        let x0 = max(0, Int(Math.floor((lx - r) / 2))), x1 = min(gw - 1, Int(Math.ceil((lx + r) / 2)))
        let y0 = max(0, Int(Math.floor((ly - r) / 2))), y1 = min(gh - 1, Int(Math.ceil((ly + r) / 2)))
        if x0 > x1 || y0 > y1 { return }
        for gy in y0...y1 {
            for gx in x0...x1 {
                let d = Float(Math.hypot(Double(gx * 2 + 1) - lx, Double(gy * 2 + 1) - ly) / r), i = gy * gw + gx
                if d < v[i] { v[i] = d }
            }
        }
    }
    ajout(OX + h.x, OY + h.y - 6, G.nuitT > 0 ? 50 : 58)
    for l in G.lumieres { ajout(OX + l.x, OY + l.y, l.r + Math.sin(G.t * 9 + l.x) * 1.5) }
    for t in G.tirs { ajout(OX + t.x, OY + t.y, 10) }
    for a in G.ames { ajout(OX + a.x, OY + a.y, 8) }
    for b in G.tirsE where b.sorte != "os" { ajout(OX + b.x, OY + b.y, 9) }
    for e in G.ennemis {
        if e.type == "fantome" && e.alpha > 0.4 { ajout(OX + e.x, OY + centreY(e), 15 * e.alpha) }
        if e.boss { ajout(OX + e.x, OY + centreY(e), 26) }
        if e.apparition > 0 { ajout(OX + e.x, OY + e.y, 10) }
    }
    if h.s.orbes > 0 { ajout(OX + h.x, OY + h.y - 5, 24) }
    if G.nettoyee { ajout(OX + Double(ARW) / 2, OY - 6, 22) }
    if G.sanctuaire != nil { ajout(OX + Double(ARW) / 2, OY + autelY() - 8, 46) }
    if let q = G.special { ajout(OX + q.x, OY + q.y - 8, 42) }
    for z in G.zones where z.sorte != "ronce" && z.sorte != "toile" { ajout(OX + z.x, OY + z.y, z.r + 10) }
    for f in G.frappes { ajout(OX + f.x, OY + f.y, f.r + 10) }
    for r in G.rayons { var k = 0.0; while k < r.l { ajout(OX + r.x + Math.cos(r.a) * k, OY + r.y + Math.sin(r.a) * k, r.attente > 0 ? 7 : 15); k += 12 } }
    if G.croissantT > 0 { ajout(OX + h.x, OY + h.y - 5, 72) }
    if G.mareeT > 0 { ajout(OX + h.x, OY + h.y, G.mareeY + 20) }
    for a in G.allies { ajout(OX + a.x, OY + a.y, 12) }
    for c in G.chutes { ajout(OX + c.x, OY + c.y, 10) }
    for x in G.explosions { ajout(OX + x.x, OY + x.y, 28) }
    let lim = Int(Math.ceil(Double(ST + HUDH) / 2))
    let niveaux: [UInt8] = [0, 70, 140, 205]
    for gy in 0..<gh {
        for gx in 0..<gw {
            let i = gy * gw + gx
            var a: UInt8 = 0
            if gy >= lim {
                let idx = max(0, min(3, Int((v[i] * 3.2 + BAYER[(gy % 2) * 2 + (gx % 2)] - 0.35).rounded(.down))))
                a = niveaux[idx]
            }
            noirImg[i * 4 + 3] = a
        }
    }
    noirV = v
    noirCnv.putImageData(noirImg, gw, gh)
    ctx.drawImage(noirCnv, 0, 0, Double(gw * 2), Double(gh * 2))
}

func dessinerHud() {
    let p = G.partie!, C = CHAPITRES[p.ch], y0 = Double(ST)
    // bandeau translucide : le mur du décor reste visible au-dessus, jusque derrière l'encoche
    ctx.globalAlpha = 0.55; ctx.fillStyle = "#07050c"; ctx.fillRect(0, Double(ST), Double(LW), Double(HUDH - 1))
    ctx.globalAlpha = 0.3; ctx.fillRect(0, Double(ST - 2), Double(LW), 2)
    ctx.globalAlpha = 1
    ctx.fillStyle = "#1f1830"; ctx.fillRect(0, Double(ST + HUDH - 1), Double(LW), 1)
    panneau(4, y0 + 2, 16, 16)
    ctx.drawImage((SPiconesP["pause"] ?? sp("")).n, 10, y0 + 7)
    G.ui.append(ZoneUi(x: 0, y: 0, w: 26, h: y0 + 22, fn: { G.scene = "pause"; inp.actif = false; SFX.jouer("ui") }))
    if p.tuto { texte(ctx, L("TUTORIEL", "TUTORIAL"), Double(LW) / 2, y0 + 7, "#b9b2d6", 1, "c") }
    else {
        texte(ctx, p.quotidien ? L("NUIT DU JOUR", "NIGHT OF THE DAY") : nomChap(p.ch), Double(LW) / 2, y0 + 3, "#b9b2d6", 1, "c")
        let ts = G.typeSalle, couleurs = ["boss": "#ff6a5a", "champion": "#ff6a5a", "sanctuaire": "#7fffb0", "colporteur": "#ffb347", "pacte": "#ff5a6a", "epreuve": "#ffd27a"]
        var nomS = L("SALLE ", "ROOM ") + String(p.salle + 1) + "/" + String(p.total)
        if ts == "boss" { nomS = "BOSS" } else if ts == "champion" { nomS = "CHAMPION" }
        else if ts == "epreuve" && !G.nettoyee { nomS = L("VAGUE ", "WAVE ") + String(3 - G.vagues) + "/3" }
        texte(ctx, nomS, Double(LW) / 2, y0 + 12, couleurs[ts] ?? "#f2eefc", 1, "c")
        // lunes noires de la partie
        for k in 0..<p.noires { poserDisque(Double(26 + k * 5), y0 + 6, 2, "#0a0612", 1); poserDisque(Double(26 + k * 5), y0 + 6, 2.4, "#c0a8ff", 0.9, 1.4) }
    }
    let ws = Double(largeurTexte(String(p.ames))), saut = G.bump > 0 ? -Math.round(Math.sin(G.bump / 0.22 * Math.PI) * 2) : 0
    texte(ctx, String(p.ames), Double(LW) - 5, y0 + 12 + saut, G.bump > 0 ? "#bfe0ff" : "#f2eefc", 1, "d")
    ctx.drawImage(sp("ame").n, Double(LW) - 10 - ws, y0 + 14 + saut)
    let nv = L("NIV.", "LV.") + String(p.niveau), wn = Double(largeurTexte(nv))
    texte(ctx, nv, 4, y0 + 21, "#ffd27a", 1)
    let bx = 8 + wn, bw = Double(LW) - bx - 4
    ctx.fillStyle = "#3b3358"; ctx.fillRect(bx, y0 + 21, bw, 7)
    ctx.fillStyle = "#07050c"; ctx.fillRect(bx + 1, y0 + 22, bw - 2, 5)
    let f = Math.round((bw - 2) * Math.min(1, Double(p.xp) / Double(besoinXp(p.niveau))))
    ctx.fillStyle = C.accent; ctx.fillRect(bx + 1, y0 + 22, f, 5)
    ctx.fillStyle = "#ffffff"; ctx.globalAlpha = 0.35; ctx.fillRect(bx + 1, y0 + 22, f, 1); ctx.globalAlpha = 1
    if let boss = G.ennemis.first(where: { $0.boss && !$0.mort }) {
        let by = OY - Double(MURH) + 3
        texte(ctx, boss.champion ? nomChampion(boss.type) : nomBoss(p.ch), Double(LW) / 2, by, "#ffd27a", 1, "c")
        let w = Double(ARW - 20), x = OX + 10
        ctx.fillStyle = "#d9a441"; ctx.fillRect(x - 1, by + 10, w + 2, 6)
        ctx.fillStyle = "#07050c"; ctx.fillRect(x, by + 11, w, 4)
        ctx.fillStyle = "#c0202f"; ctx.fillRect(x, by + 11, Math.round(w * Math.max(0, boss.pv / boss.pvMax)), 4)
        ctx.fillStyle = "#ff8a8a"; ctx.fillRect(x, by + 11, Math.round(w * Math.max(0, boss.pv / boss.pvMax)), 1)
        // repères : la vie à laquelle le boss change
        let seuils: [Double] = boss.type == "lune" ? [0.8, 0.6, 0.4, 0.2] : (["comte", "dame", "diva"].contains(boss.type) ? [0.5] : [])
        for q in seuils where boss.pv > boss.pvMax * q { ctx.fillStyle = "#ffd27a"; ctx.fillRect(x + Math.round(w * q), by + 10, 1, 6) }
    }
}

func dessinerJoystick() {
    if !inp.actif || G.scene != "jeu" { return }
    let ox = Math.round(inp.ox), oy = Math.round(inp.oy)
    ctx.drawImage(spT("joyFond"), ox - 19, oy - 19)
    ctx.drawImage(spT("joyAnneau"), ox - 19, oy - 19)
    var dx = inp.x - inp.ox, dy = inp.y - inp.oy
    let l = Math.hypot(dx, dy)
    if l > 12 { dx = dx / l * 12; dy = dy / l * 12 }
    ctx.drawImage(spT("joyBouton"), Math.round(ox + dx - 9), Math.round(oy + dy - 9))
    ctx.drawImage(spT("joyBord"), Math.round(ox + dx - 9), Math.round(oy + dy - 9))
}

func dessinerBanniere() {
    guard let b = G.banniere else { return }
    let a = Math.min(Math.min(1, b.t * 2), (2.6 - b.t) * 3)
    let y = OY + Math.floor(Double(ARH) * 0.32)
    let dx = Math.round((1 - easeOutBack(Math.min(1, (2.6 - b.t) / 0.5))) * -Double(LW) * 0.5) + Math.round(Math.min(0, b.t - 0.4) * -Double(LW) * 1.5)
    ctx.globalAlpha = 0.65 * a; ctx.fillStyle = "#07050c"; ctx.fillRect(0, y - 6, Double(LW), 34); ctx.globalAlpha = a
    ctx.fillStyle = CHAPITRES[G.partie!.ch].accent; ctx.fillRect(0, y - 6, Double(LW), 1); ctx.fillRect(0, y + 27, Double(LW), 1)
    let l1 = b.l1(), l2 = b.l2()
    texte(ctx, l1, Double(LW) / 2 + dx, y, CHAPITRES[G.partie!.ch].accent, 1, "c")
    let sc = largeurTexte(l2, 2) <= LW - 8 ? 2 : 1
    texte(ctx, l2, Double(LW) / 2 - dx, y + (sc == 2 ? 11 : 13) + flotte(3, 1), "#f2eefc", sc, "c")
    ctx.globalAlpha = 1
}

func voile(_ a: Double) { ctx.globalAlpha = a; ctx.fillStyle = "#07050c"; ctx.fillRect(0, 0, Double(LW), Double(LH)); ctx.globalAlpha = 1 }
