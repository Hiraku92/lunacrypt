'use strict';
// Effets sonores synthétisés (Web Audio) : aucun fichier, réverbération de cathédrale, légère variation à chaque son.
const SFX = {
  ctx: null, sortie: null, revIn: null, bruit: null, actif: true, dernier: {}, combo: 0, comboT: 0,

  init() {
    if (this.ctx && (this.ctx.state === 'closed' || this.ctx.state === 'interrupted' || this.bloque)) this.recreer();
    if (this.ctx) { if (this.ctx.state !== 'running') this.ctx.resume().catch(() => { this.bloque = true; }); return; }
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return;
    // iPhone : se mélange à la musique en cours et suit le bouton silencieux, comme un jeu classique
    try { if (navigator.audioSession) navigator.audioSession.type = 'ambient'; } catch (e) { /* rien */ }
    const c = this.ctx = new AC();
    const comp = c.createDynamicsCompressor();
    comp.threshold.value = -16; comp.ratio.value = 4; comp.attack.value = 0.003; comp.release.value = 0.25;
    const doux = c.createBiquadFilter(); doux.type = 'lowpass'; doux.frequency.value = 8500;
    this.sortie = c.createGain(); this.sortie.gain.value = this.actif ? 0.6 : 0;
    this.sortie.connect(doux); doux.connect(comp); comp.connect(c.destination);

    // Réverbération : réponse impulsionnelle générée (grande nef de pierre)
    const len = Math.floor(c.sampleRate * 2.8), ir = c.createBuffer(2, len, c.sampleRate);
    for (let ch = 0; ch < 2; ch++) {
      const d = ir.getChannelData(ch);
      for (let i = 0; i < len; i++) {
        const t = i / len;
        const attaque = i < c.sampleRate * 0.012 ? i / (c.sampleRate * 0.012) : 1;
        d[i] = (Math.random() * 2 - 1) * Math.pow(1 - t, 3.4) * attaque;
      }
    }
    const rev = c.createConvolver(); rev.buffer = ir;
    const revFiltre = c.createBiquadFilter(); revFiltre.type = 'lowpass'; revFiltre.frequency.value = 3000;
    const revHp = c.createBiquadFilter(); revHp.type = 'highpass'; revHp.frequency.value = 180;
    this.revIn = c.createGain();
    const revOut = c.createGain(); revOut.gain.value = 0.42;
    this.revIn.connect(revHp); revHp.connect(revFiltre); revFiltre.connect(rev); rev.connect(revOut); revOut.connect(this.sortie);

    const nb = c.createBuffer(1, c.sampleRate, c.sampleRate);
    const nd = nb.getChannelData(0);
    for (let i = 0; i < nd.length; i++) nd[i] = Math.random() * 2 - 1;
    this.bruit = nb;
    // Déverrouillage iOS
    const s = c.createBufferSource(); s.buffer = c.createBuffer(1, 1, 22050); s.connect(c.destination); s.start(0);
  },

  // retour au premier plan : on relance le son ; s'il ne repart pas, le contexte sera recréé au prochain toucher
  reveil() {
    const c = this.ctx;
    if (!c) return;
    this.bloque = false;
    c.resume().then(() => { if (c.state !== 'running') this.bloque = true; }).catch(() => { this.bloque = true; });
    if (typeof MUSIQUE !== 'undefined') MUSIQUE.relancer();
  },
  recreer() {
    try { this.ctx.close(); } catch (e) { /* déjà fermé */ }
    this.ctx = null; this.bloque = false;
    if (typeof MUSIQUE !== 'undefined') { MUSIQUE.sortie = null; MUSIQUE.relancer(); }
  },

  regler(actif) {
    this.actif = actif;
    if (this.ctx) this.sortie.gain.setTargetAtTime(actif ? 0.6 : 0, this.ctx.currentTime, 0.03);
  },

  enveloppe(g, t, a, pic, d) {
    g.gain.setValueAtTime(0.0001, t);
    g.gain.exponentialRampToValueAtTime(Math.max(pic, 0.0002), t + a);
    g.gain.exponentialRampToValueAtTime(0.0001, t + a + d);
  },
  router(noeud, envoi) {
    noeud.connect(this.sortie);
    if (envoi > 0) { const s = this.ctx.createGain(); s.gain.value = envoi; noeud.connect(s); s.connect(this.revIn); }
  },
  ton(type, f0, f1, t, dur, vol, envoi = 0.2, a = 0.004) {
    const c = this.ctx, o = c.createOscillator(), g = c.createGain();
    o.type = type;
    o.frequency.setValueAtTime(f0, t);
    if (f1 && f1 !== f0) o.frequency.exponentialRampToValueAtTime(f1, t + a + dur);
    this.enveloppe(g, t, a, vol, dur);
    o.connect(g); this.router(g, envoi);
    o.start(t); o.stop(t + a + dur + 0.05);
    return o;
  },
  souffle(t, dur, vol, ftype, f0, f1, q = 1, envoi = 0.15, a = 0.002) {
    const c = this.ctx, s = c.createBufferSource();
    s.buffer = this.bruit;
    const f = c.createBiquadFilter(); f.type = ftype; f.Q.value = q;
    f.frequency.setValueAtTime(f0, t);
    if (f1) f.frequency.exponentialRampToValueAtTime(f1, t + a + dur);
    const g = c.createGain();
    this.enveloppe(g, t, a, vol, dur);
    s.connect(f); f.connect(g); this.router(g, envoi);
    s.start(t, Math.random() * 0.6, dur + a + 0.05);
  },
  cloche(f, t, dur, vol, envoi = 0.45, partiels = [[1, 1], [2, 0.32], [2.76, 0.16], [5.4, 0.05]]) {
    for (const [m, v] of partiels) this.ton('sine', f * m, null, t, dur / Math.sqrt(m), vol * v, envoi, 0.003);
  },

  jouer(nom, force = 1) {
    if (typeof vibrer === 'function') vibrer(nom);
    if (!this.ctx || !this.actif || this.ctx.state !== 'running') return;
    const t = this.ctx.currentTime + 0.004, now = performance.now();
    const ecart = { lancer: 55, touche: 40, ame: 30, tirE: 70, os: 70, orbite: 60, apparition: 60, foudre: 90, explosion: 70, esquive: 80 }[nom] || 0;
    if (ecart && this.dernier[nom] && now - this.dernier[nom] < ecart) return;
    this.dernier[nom] = now;
    const v = () => 1 + (Math.random() - 0.5) * 0.12;
    switch (nom) {
      case 'lancer':
        this.souffle(t, 0.075, 0.07, 'bandpass', 3200 * v(), 1100, 1.4, 0.06);
        this.ton('triangle', 1700 * v(), 1000, t, 0.03, 0.018, 0.05);
        break;
      case 'touche':
        this.ton('triangle', 250 * v(), 115, t, 0.08, 0.13 * force, 0.08);
        this.souffle(t, 0.03, 0.05 * force, 'highpass', 3200, null, 0.7, 0.04);
        break;
      case 'orbite':
        this.ton('triangle', 520 * v(), 300, t, 0.05, 0.06, 0.15);
        this.ton('sine', 2093 * v(), null, t, 0.12, 0.015, 0.4);
        break;
      case 'crit':
        this.ton('triangle', 230 * v(), 100, t, 0.09, 0.15, 0.08);
        this.cloche(1568 * v(), t, 0.45, 0.045, 0.5);
        break;
      case 'mortSquelette':
        for (let i = 0; i < 6; i++) {
          const tt = t + i * (0.028 + Math.random() * 0.025);
          this.souffle(tt, 0.03, 0.09 * (1 - i * 0.13), 'bandpass', 1900 + Math.random() * 1600, null, 9, 0.25);
        }
        this.ton('sine', 150, 60, t, 0.13, 0.12, 0.1);
        break;
      case 'mortChauve':
        this.ton('sine', 1750 * v(), 2700, t, 0.06, 0.04, 0.4);
        this.ton('sine', 2600 * v(), 1300, t + 0.06, 0.1, 0.035, 0.4);
        this.souffle(t, 0.12, 0.02, 'bandpass', 1500, 600, 2, 0.3);
        break;
      case 'mortFantome': {
        const o = this.ton('sine', 640 * v(), 260, t, 0.7, 0.05, 0.75, 0.04);
        const lfo = this.ctx.createOscillator(), lg = this.ctx.createGain();
        lfo.frequency.value = 7; lg.gain.value = 18; lfo.connect(lg); lg.connect(o.frequency);
        lfo.start(t); lfo.stop(t + 0.8);
        this.souffle(t, 0.6, 0.015, 'bandpass', 900, 400, 3, 0.7, 0.05);
        break;
      }
      case 'mortChevalier':
        for (const [f, vv] of [[330, 1], [831, 0.5], [1290, 0.32], [1960, 0.18]]) this.ton('sine', f * v(), null, t, 0.8, 0.055 * vv, 0.45);
        this.souffle(t, 0.05, 0.07, 'highpass', 2000, null, 0.7, 0.2);
        this.ton('sine', 120, 50, t, 0.2, 0.12, 0.1);
        break;
      case 'ame': {
        const gamme = [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 26, 28];
        if (now - this.comboT > 450) this.combo = 0;
        const f = 880 * Math.pow(2, gamme[Math.min(this.combo, gamme.length - 1)] / 12);
        this.combo++; this.comboT = now;
        this.ton('sine', f, null, t, 0.2, 0.045, 0.35, 0.003);
        this.ton('triangle', f * 2, null, t, 0.07, 0.01, 0.3, 0.003);
        break;
      }
      case 'niveau':
        [523.25, 659.25, 783.99, 1046.5, 1318.5].forEach((f, i) => this.cloche(f, t + i * 0.085, 1.5, 0.06, 0.55));
        this.souffle(t, 0.9, 0.012, 'highpass', 5000, null, 0.7, 0.6, 0.3);
        break;
      case 'choix':
        this.cloche(783.99, t, 0.9, 0.06, 0.5);
        this.cloche(1046.5, t + 0.09, 1.3, 0.07, 0.5);
        break;
      case 'ui':
        this.ton('sine', 1250, 950, t, 0.04, 0.035, 0.08);
        break;
      case 'porte':
        this.cloche(98, t, 2.8, 0.09, 0.55, [[1, 1], [2, 0.5], [2.4, 0.3], [3, 0.2], [4.5, 0.08]]);
        this.souffle(t + 0.05, 0.9, 0.02, 'bandpass', 500, 3500, 2, 0.6, 0.3);
        break;
      case 'salle':
        this.souffle(t, 0.4, 0.045, 'lowpass', 300, 2600, 0.7, 0.35, 0.14);
        break;
      case 'blesse':
        this.ton('sine', 115, 45, t, 0.2, 0.28, 0.05);
        this.souffle(t, 0.09, 0.1, 'lowpass', 1400, 300, 0.7, 0.05);
        break;
      case 'tirE':
        this.ton('triangle', 560 * v(), 270, t, 0.1, 0.028, 0.25);
        break;
      case 'os':
        this.souffle(t, 0.05, 0.05, 'bandpass', 950 * v(), null, 4, 0.12);
        break;
      case 'charge':
        this.souffle(t, 0.28, 0.045, 'lowpass', 400, 2600, 0.8, 0.15, 0.06);
        break;
      case 'apparition':
        this.ton('sine', 220 * v(), 440, t, 0.45, 0.018, 0.6, 0.15);
        break;
      case 'boss':
        this.cloche(73.4, t, 4.5, 0.15, 0.65, [[0.5, 0.6], [1, 1], [1.19, 0.5], [1.5, 0.4], [2, 0.3], [2.74, 0.15], [3.8, 0.06]]);
        this.cloche(73.4, t + 1.6, 4, 0.11, 0.65, [[0.5, 0.6], [1, 1], [1.19, 0.5], [1.5, 0.4], [2, 0.3]]);
        break;
      case 'bossMort':
        this.cloche(65.4, t, 4.5, 0.15, 0.65, [[0.5, 0.6], [1, 1], [1.5, 0.4], [2, 0.3], [3, 0.12]]);
        [1318.5, 1046.5, 783.99, 659.25, 523.25].forEach((f, i) => this.cloche(f, t + 0.4 + i * 0.1, 1.4, 0.045, 0.6));
        break;
      case 'soin':
        [659.25, 880, 1174.66].forEach((f, i) => this.ton('sine', f, null, t + i * 0.07, 0.55, 0.045, 0.6, 0.02));
        break;
      case 'mortJoueur':
        [392, 329.63, 261.63, 196].forEach((f, i) => this.cloche(f, t + i * 0.24, 2, 0.075, 0.65));
        this.ton('sine', 80, 40, t, 0.6, 0.2, 0.2);
        break;
      case 'foudre':
        this.souffle(t, 0.14, 0.07, 'highpass', 2600, null, 0.7, 0.25);
        this.ton('square', 1500 * v(), 220, t, 0.09, 0.018, 0.25);
        break;
      case 'explosion':
        this.souffle(t, 0.4, 0.11, 'lowpass', 1000, 110, 0.8, 0.3, 0.004);
        this.ton('sine', 95 * v(), 38, t, 0.3, 0.16, 0.15);
        break;
      case 'bouclier':
        this.cloche(660 * v(), t, 0.7, 0.06, 0.5);
        this.souffle(t, 0.12, 0.04, 'bandpass', 2600, 900, 2, 0.3);
        break;
      case 'esquive':
        this.souffle(t, 0.13, 0.05, 'bandpass', 1600, 4200, 1.5, 0.15);
        break;
      case 'rire':
        // rire grave du comte : « ha... ha... ha » qui descend, dans la réverbération
        [0, 0.2, 0.42, 0.66].forEach((d, i) => {
          this.ton('sawtooth', 190 - i * 18, 140 - i * 15, t + d, 0.16, 0.05, 0.7, 0.02);
          this.souffle(t + d, 0.14, 0.05, 'bandpass', 700 - i * 60, null, 3, 0.6);
        });
        this.cloche(55, t, 3, 0.1, 0.7, [[1, 1], [2, 0.4], [3, 0.15]]);
        break;
      case 'nuee':
        for (let i = 0; i < 10; i++) this.souffle(t + i * 0.035, 0.05, 0.05, 'bandpass', 1800 + Math.random() * 1600, null, 2, 0.2);
        this.ton('sine', 300, 900, t, 0.35, 0.03, 0.4);
        break;
      case 'sang':
        this.souffle(t, 0.22, 0.12, 'lowpass', 2600, 300, 1, 0.3);
        this.ton('square', 220 * v(), 60, t, 0.12, 0.05, 0.2);
        break;
      case 'transfo':
        this.cloche(49, t, 5, 0.17, 0.8, [[0.5, 0.7], [1, 1], [1.19, 0.6], [1.5, 0.4], [2, 0.3]]);
        this.souffle(t, 1.6, 0.08, 'lowpass', 200, 3000, 1, 0.6, 0.6);
        break;
      case 'victoire':
        [523.25, 659.25, 783.99, 1046.5, 783.99, 1046.5, 1318.5].forEach((f, i) => this.cloche(f, t + i * 0.13, 1.8, 0.06, 0.55));
        break;
    }
  },
};
