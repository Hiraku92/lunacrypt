'use strict';
// Musique des mondes : fichiers « musique/mondeN.mp4 » déjà préparés pour boucler sans coupure (fin fondue dans le début).
// Lue par Web Audio (boucle exacte, fondus, volume réglable aussi sur iPhone), sur le même contexte que les bruitages.
const MUSIQUE = {
  pistes: { 0: 'monde1', 1: 'monde2' },   // monde -> fichier (les mondes sans musique restent silencieux)
  actif: true, volume: 0.42,
  tampons: {}, enCours: {}, actuelle: null, source: null, gain: null, sortie: null,

  lire(url) {
    // fetch, ou XMLHttpRequest si la vue web de l'iPhone refuse fetch sur un fichier local
    return fetch(url).then(r => { if (!r.ok) throw new Error(r.status); return r.arrayBuffer(); }).catch(() => new Promise((ok, ko) => {
      const x = new XMLHttpRequest();
      x.open('GET', url); x.responseType = 'arraybuffer';
      x.onload = () => (x.response && x.response.byteLength ? ok(x.response) : ko(new Error('vide')));
      x.onerror = ko; x.send();
    }));
  },
  charger(nom) {
    const c = SFX.ctx;
    if (this.tampons[nom] || this.enCours[nom] || !c) return;
    this.enCours[nom] = true;
    this.lire('musique/' + nom + '.mp4')
      .then(d => new Promise((ok, ko) => c.decodeAudioData(d, ok, ko)))
      .then(b => { this.tampons[nom] = b; })
      .catch(() => { this.tampons[nom] = 'absent'; });
  },
  prete() {
    const c = SFX.ctx;
    if (!c || c.state !== 'running') return false;
    if (this.sortie && this.sortie.context !== c) { this.sortie = null; this.relancer(); }
    if (!this.sortie) { this.sortie = c.createGain(); this.sortie.gain.value = this.actif ? 1 : 0; this.sortie.connect(c.destination); }
    return true;
  },
  // appelé à chaque image : choisit la piste voulue selon l'écran, avec fondus
  maj() {
    if (!this.prete()) return;
    const sc = G.scene, p = G.partie;
    const enJeu = p && !p.tuto && (sc === 'jeu' || sc === 'don' || sc === 'pause' || sc === 'sanctuaire' || sc === 'reglages' || sc === 'dialogue');
    const voulue = enJeu ? this.pistes[p.ch] || null : null;
    if (voulue) this.charger(voulue);
    if (voulue !== this.actuelle) {
      if (voulue && !(this.tampons[voulue] instanceof AudioBuffer)) { if (this.source) this.arreter(0.8); return; }
      this.arreter(this.actuelle ? 1.2 : 0);
      if (voulue) this.demarrer(voulue);
    }
    // plus bas en pause, au choix d'un don et dans les dialogues
    if (this.gain) {
      const k = sc === 'jeu' ? 1 : 0.45;
      this.gain.gain.setTargetAtTime(this.volume * k, SFX.ctx.currentTime, 0.25);
    }
  },
  demarrer(nom) {
    const c = SFX.ctx, s = c.createBufferSource(), g = c.createGain();
    s.buffer = this.tampons[nom]; s.loop = true;
    g.gain.setValueAtTime(0.0001, c.currentTime);
    g.gain.exponentialRampToValueAtTime(this.volume, c.currentTime + 1.5);
    s.connect(g); g.connect(this.sortie); s.start();
    this.source = s; this.gain = g; this.actuelle = nom;
  },
  arreter(duree) {
    if (this.source) {
      const c = SFX.ctx, s = this.source, g = this.gain;
      g.gain.cancelScheduledValues(c.currentTime);
      g.gain.setValueAtTime(Math.max(0.0001, g.gain.value), c.currentTime);
      g.gain.exponentialRampToValueAtTime(0.0001, c.currentTime + Math.max(0.05, duree));
      s.stop(c.currentTime + Math.max(0.05, duree) + 0.05);
    }
    this.source = null; this.gain = null; this.actuelle = null;
  },
  relancer() {
    if (this.source) { try { this.source.stop(); } catch (e) { /* déjà arrêtée */ } }
    this.source = null; this.gain = null; this.actuelle = null;
  },
  regler(actif) {
    this.actif = actif;
    if (this.sortie) this.sortie.gain.setTargetAtTime(actif ? 1 : 0, SFX.ctx.currentTime, 0.1);
  },
};
