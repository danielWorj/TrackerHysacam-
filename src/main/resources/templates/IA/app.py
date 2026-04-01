"""
Endpoint principal :
    POST /analyze
        Form-data : file=<image>
        Réponse JSON :
        {
            "detected": true,
            "score_gravite": 0.74,
            "label": "Bac débordant",
            "details": {
                "num_detections": 2,
                "max_confidence": 0.87,
                "fill_ratio": 0.65,
                "model_used": "yolov8n_custom"
            }
        }
"""

import os
import io
import math
import logging
from pathlib import Path
from typing import Optional

import numpy as np
from flask import Flask, request, jsonify
from PIL import Image

# ─── Configuration ────────────────────────────────────────────────────────────

# Chemin vers le modèle custom HYSACAM (si disponible).
# Sinon le service retombe sur yolov8n.pt (poids COCO téléchargés auto).
CUSTOM_MODEL_PATH = os.getenv("HYSACAM_MODEL_PATH", "best_waste_detection.pt")

# Classes COCO à retenir comme "déchets / poubelle" si modèle custom absent.
# On cible les classes les plus proches dans COCO 80 :
#   28 = suitcase, 39 = bottle, 41 = cup, 60 = dining table,
#   73 = book (souvent des emballages), 67 = cell phone (déchets électroniques)
# Ajustez selon vos résultats terrain.
# Élargi pour couvrir bouteilles, sacs, mobilier, emballages en vrac
COCO_TRASH_CLASSES: set[int] = {
    24, 25, 26, 27, 28,
    39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55,
    56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72,
    73, 74, 75, 76, 77, 78, 79,
}

# Seuils de confiance
# Abaissé à 0.15 pour capter davantage de déchets sur scènes de dépôts sauvages.
CONF_THRESHOLD = 0.15   # confidence minimale pour accepter une détection
IOU_THRESHOLD  = 0.40   # NMS IoU threshold (réduit pour garder les bbox adjacentes)

# ─── Chargement du modèle ─────────────────────────────────────────────────────

logging.basicConfig(level=logging.INFO, format="%(levelname)s  %(message)s")
log = logging.getLogger("hysacam")

try:
    from ultralytics import YOLO  # pip install ultralytics

    if Path(CUSTOM_MODEL_PATH).exists():
        model = YOLO(CUSTOM_MODEL_PATH)
        MODEL_LABEL = "yolov8_custom_hysacam"
        log.info("Modèle HYSACAM custom chargé : %s", CUSTOM_MODEL_PATH)
    else:
        # Fallback : YOLOv8n pré-entraîné COCO (téléchargement auto ~6 Mo)
        model = YOLO("yolov8n.pt")
        MODEL_LABEL = "yolov8n_coco_fallback"
        log.warning(
            "Modèle custom '%s' introuvable. Fallback sur yolov8n COCO.", CUSTOM_MODEL_PATH
        )

    YOLO_AVAILABLE = True

except ImportError:
    log.error("ultralytics non installé (pip install ultralytics). Mode MOCK activé.")
    model = None
    MODEL_LABEL = "mock"
    YOLO_AVAILABLE = False

# ─── Application Flask ────────────────────────────────────────────────────────

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = 20 * 1024 * 1024  # 20 Mo max


# ─── Fonctions utilitaires ────────────────────────────────────────────────────

def _image_from_request() -> Optional[Image.Image]:
    """Extrait et valide l'image envoyée dans la requête multipart."""
    if "file" not in request.files:
        return None
    file = request.files["file"]
    if file.filename == "":
        return None
    data = file.read()
    return Image.open(io.BytesIO(data)).convert("RGB")


def _compute_fill_ratio(box, img_w: int, img_h: int) -> float:
    """
    Ratio surface bbox / surface image.
    Une grande bbox par rapport à l'image → poubelle prend beaucoup de place
    → probablement plus pleine / grave.
    """
    x1, y1, x2, y2 = box
    bbox_area = max(0, x2 - x1) * max(0, y2 - y1)
    img_area = img_w * img_h
    return bbox_area / img_area if img_area > 0 else 0.0


def _compute_score(detections: list[dict], img_w: int, img_h: int) -> dict:
    """
    Calcule le score de gravité 0.0–1.0 à partir des détections YOLO.

    Formule :
        score = clip( α·conf_max + β·fill_ratio_max + γ·log1p(n) , 0, 1 )

    Pondérations empiriques (à ajuster après collecte de données terrain) :
        α = 0.40  (confiance modèle)
        β = 0.45  (taille relative de la zone détectée)
        γ = 0.15  (nombre de détections – plusieurs zones = plus grave)

    Interprétation indicative :
        < 0.20  → Poubelle propre / légèrement utilisée
        0.20–0.45 → Poubelle mi-pleine
        0.45–0.65 → Poubelle pleine, intervention bientôt nécessaire
        0.65–0.85 → Bac débordant, intervention urgente
        > 0.85  → Dépôt sauvage massif / urgence absolue
    """
    if not detections:
        return {
            "score_gravite": 0.0,
            "label": "Aucune poubelle détectée",
            "num_detections": 0,
            "max_confidence": 0.0,
            "fill_ratio": 0.0,
        }

    confidences   = [d["confidence"] for d in detections]
    fill_ratios   = [_compute_fill_ratio(d["box"], img_w, img_h) for d in detections]

    conf_max  = max(confidences)
    fill_max  = min(max(fill_ratios), 1.0)  # plafonné à 1
    n         = len(detections)

    # Nouvelle pondération : fill_ratio^0.5 amplifie les petits ratios
    # (tas de déchets couvrant 10 % de l'image → fill sqrt = 0.316)
    alpha, beta, gamma = 0.35, 0.50, 0.15
    fill_sqrt = min(fill_max ** 0.5, 1.0)  # amplification non-linéaire
    raw_score = alpha * conf_max + beta * fill_sqrt + gamma * math.log1p(n) / math.log1p(10)
    score = round(min(max(raw_score, 0.0), 1.0), 3)

    # Label lisible
    if score < 0.20:
        label = "Poubelle propre"
    elif score < 0.45:
        label = "Poubelle mi-pleine"
    elif score < 0.65:
        label = "Poubelle pleine"
    elif score < 0.85:
        label = "Bac débordant – intervention urgente"
    else:
        label = "Dépôt sauvage – urgence absolue"

    return {
        "score_gravite": score,
        "label": label,
        "num_detections": n,
        "max_confidence": round(conf_max, 4),
        "fill_ratio": round(fill_max, 4),
    }


def _run_yolo(image: Image.Image) -> list[dict]:
    """
    Exécute YOLOv8 sur l'image PIL et retourne les détections pertinentes.
    Si le modèle est custom (classe unique 'trash' ou 'poubelle'), toutes
    les détections sont retenues. Sinon on filtre sur COCO_TRASH_CLASSES.
    """
    if not YOLO_AVAILABLE or model is None:
        # Mode mock – retourne une détection simulée pour les tests
        log.warning("Mode MOCK : résultat simulé.")
        return [{
            "class_id": 0,
            "class_name": "poubelle_mock",
            "confidence": 0.72,
            "box": [50, 80, 300, 400],
        }]

    results = model.predict(
        source=image,
        conf=CONF_THRESHOLD,
        iou=IOU_THRESHOLD,
        verbose=False,
    )[0]  # premier (et unique) résultat

    detections = []
    for box in results.boxes:
        cls_id = int(box.cls.item())
        conf   = float(box.conf.item())
        xyxy   = box.xyxy[0].tolist()  # [x1, y1, x2, y2]

        # Si modèle custom → accepter toutes les classes
        # Si fallback COCO → filtrer sur les classes "déchets"
        if MODEL_LABEL != "yolov8n_coco_fallback" or cls_id in COCO_TRASH_CLASSES:
            detections.append({
                "class_id":   cls_id,
                "class_name": results.names[cls_id],
                "confidence": conf,
                "box":        xyxy,
            })

    return detections


# ─── Routes ───────────────────────────────────────────────────────────────────

@app.route("/", methods=["GET"])
def index():
    """Interface HTML de test pour l'analyse d'images de poubelles."""
    html = """<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>HYSACAM — Analyse Poubelle</title>
  <link href="https://fonts.googleapis.com/css2?family=Syne:wght@400;600;800&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet"/>
  <style>
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

    :root {
      --bg: #0d0f0e;
      --surface: #141714;
      --border: #232823;
      --accent: #a3e635;
      --accent-dim: #6b9922;
      --text: #e8ede8;
      --muted: #5c6b5c;
      --danger: #f87171;
      --warn: #fbbf24;
      --ok: #a3e635;
    }

    body {
      background: var(--bg);
      color: var(--text);
      font-family: 'Syne', sans-serif;
      min-height: 100vh;
      display: flex;
      flex-direction: column;
      align-items: center;
      padding: 48px 24px 80px;
      position: relative;
      overflow-x: hidden;
    }

    body::before {
      content: '';
      position: fixed; inset: 0;
      background-image: url("data:image/svg+xml,%3Csvg viewBox='0 0 200 200' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='4' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)' opacity='0.04'/%3E%3C/svg%3E");
      pointer-events: none; z-index: 999; opacity: 0.5;
    }

    header {
      width: 100%; max-width: 720px;
      display: flex; align-items: center; justify-content: space-between;
      margin-bottom: 56px;
    }

    .logo {
      font-size: 13px; font-weight: 600; letter-spacing: 0.18em;
      text-transform: uppercase; color: var(--accent);
    }

    .badge {
      font-family: 'JetBrains Mono', monospace;
      font-size: 11px; color: var(--muted);
      border: 1px solid var(--border);
      padding: 4px 10px; border-radius: 4px;
    }

    h1 {
      font-size: clamp(2rem, 6vw, 3.5rem);
      font-weight: 800; line-height: 1.05;
      letter-spacing: -0.03em;
      max-width: 720px; width: 100%;
      margin-bottom: 16px;
    }

    h1 span { color: var(--accent); }

    .subtitle {
      color: var(--muted); font-size: 15px; max-width: 480px;
      line-height: 1.6; margin-bottom: 48px;
    }

    .drop-zone {
      width: 100%; max-width: 720px;
      border: 1.5px dashed var(--border);
      border-radius: 12px;
      padding: 48px 32px;
      display: flex; flex-direction: column;
      align-items: center; gap: 16px;
      cursor: pointer;
      transition: border-color .2s, background .2s;
      position: relative;
      background: var(--surface);
    }
    .drop-zone:hover, .drop-zone.drag-over {
      border-color: var(--accent);
      background: #161a16;
    }
    .drop-zone input[type=file] {
      position: absolute; inset: 0; opacity: 0; cursor: pointer;
    }
    .drop-icon {
      width: 48px; height: 48px; color: var(--accent-dim);
    }
    .drop-label { font-size: 14px; color: var(--muted); text-align: center; line-height: 1.5; }
    .drop-label strong { color: var(--text); }

    #preview-wrap {
      width: 100%; max-width: 720px; margin-top: 24px;
      display: none; position: relative;
    }
    #preview-wrap img {
      width: 100%; max-height: 360px; object-fit: cover;
      border-radius: 10px; border: 1px solid var(--border);
      display: block;
    }
    .remove-btn {
      position: absolute; top: 10px; right: 10px;
      background: rgba(0,0,0,.7); border: 1px solid var(--border);
      color: var(--muted); width: 30px; height: 30px;
      border-radius: 50%; cursor: pointer; font-size: 16px;
      display: flex; align-items: center; justify-content: center;
      transition: color .15s;
    }
    .remove-btn:hover { color: var(--danger); }

    .analyze-btn {
      margin-top: 28px;
      width: 100%; max-width: 720px;
      padding: 16px;
      background: var(--accent); color: #0d0f0e;
      border: none; border-radius: 10px;
      font-family: 'Syne', sans-serif; font-weight: 700; font-size: 15px;
      letter-spacing: 0.05em; text-transform: uppercase;
      cursor: pointer;
      transition: opacity .15s, transform .1s;
      display: none;
    }
    .analyze-btn:hover { opacity: .88; }
    .analyze-btn:active { transform: scale(.99); }
    .analyze-btn:disabled { opacity: .4; cursor: not-allowed; }

    #loader {
      display: none; align-items: center; gap: 12px;
      font-family: 'JetBrains Mono', monospace; font-size: 13px;
      color: var(--muted); margin-top: 24px;
    }
    .spinner {
      width: 18px; height: 18px;
      border: 2px solid var(--border);
      border-top-color: var(--accent);
      border-radius: 50%;
      animation: spin .7s linear infinite;
    }
    @keyframes spin { to { transform: rotate(360deg); } }

    #result-card {
      display: none;
      width: 100%; max-width: 720px;
      margin-top: 36px;
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 12px;
      overflow: hidden;
      animation: fadeUp .35s ease forwards;
    }
    @keyframes fadeUp {
      from { opacity: 0; transform: translateY(16px); }
      to   { opacity: 1; transform: translateY(0); }
    }

    .result-header {
      padding: 20px 28px;
      border-bottom: 1px solid var(--border);
      display: flex; align-items: center; justify-content: space-between;
    }
    .result-title {
      font-size: 11px; letter-spacing: .15em;
      text-transform: uppercase; color: var(--muted);
    }
    .result-label { font-weight: 700; font-size: 18px; }

    .score-section { padding: 28px 28px 8px; }
    .score-row {
      display: flex; justify-content: space-between; align-items: baseline;
      margin-bottom: 10px;
    }
    .score-value {
      font-family: 'JetBrains Mono', monospace;
      font-size: 42px; font-weight: 500; letter-spacing: -0.03em;
    }
    .score-desc { font-size: 12px; color: var(--muted); text-align: right; }

    .gauge-track {
      height: 8px; background: var(--border);
      border-radius: 99px; overflow: hidden; margin-bottom: 24px;
    }
    .gauge-fill {
      height: 100%; border-radius: 99px;
      transition: width .6s cubic-bezier(.22,1,.36,1);
    }

    .details-grid {
      display: grid; grid-template-columns: 1fr 1fr 1fr;
      gap: 1px; background: var(--border);
      border-top: 1px solid var(--border);
    }
    .detail-cell { background: var(--surface); padding: 18px 22px; }
    .detail-key {
      font-size: 10px; text-transform: uppercase;
      letter-spacing: .12em; color: var(--muted); margin-bottom: 6px;
    }
    .detail-val {
      font-family: 'JetBrains Mono', monospace;
      font-size: 20px; font-weight: 500;
    }
    .model-row {
      padding: 14px 28px;
      border-top: 1px solid var(--border);
      font-family: 'JetBrains Mono', monospace;
      font-size: 11px; color: var(--muted);
      display: flex; align-items: center; gap: 8px;
    }
    .model-dot {
      width: 7px; height: 7px; border-radius: 50%;
      background: var(--accent); display: inline-block;
      animation: pulse 2s infinite;
    }
    @keyframes pulse { 0%,100% { opacity: 1; } 50% { opacity: .4; } }

    #error-box {
      display: none; width: 100%; max-width: 720px;
      margin-top: 24px; padding: 16px 22px;
      background: rgba(248,113,113,.07);
      border: 1px solid rgba(248,113,113,.25);
      border-radius: 10px;
      font-family: 'JetBrains Mono', monospace; font-size: 13px;
      color: var(--danger);
    }
  </style>
</head>
<body>

<header>
  <span class="logo">HYSACAM</span>
  <span class="badge">Analyse IA · Déchets urbains</span>
</header>

<h1>Détection &amp;<br><span>Score de gravité</span></h1>
<p class="subtitle">Importez une photo de poubelle ou de dépôt de déchets. Le modèle YOLOv8 analyse l'image et calcule un indice d'urgence d'intervention.</p>

<div class="drop-zone" id="drop-zone">
  <input type="file" id="file-input" accept="image/*" />
  <svg class="drop-icon" fill="none" viewBox="0 0 48 48" stroke="currentColor" stroke-width="1.5">
    <rect x="6" y="10" width="36" height="28" rx="4"/>
    <circle cx="24" cy="24" r="6"/>
    <path d="M34 14h4"/>
  </svg>
  <div class="drop-label">
    <strong>Cliquez ou glissez une image ici</strong><br>
    JPEG, PNG, WebP — 20 Mo max
  </div>
</div>

<div id="preview-wrap">
  <img id="preview-img" src="" alt="Aperçu"/>
  <button class="remove-btn" id="remove-btn" title="Supprimer">&#10005;</button>
</div>

<button class="analyze-btn" id="analyze-btn">Analyser l'image</button>

<div id="loader">
  <div class="spinner"></div>
  Inférence en cours…
</div>

<div id="error-box"></div>

<div id="result-card">
  <div class="result-header">
    <span class="result-title">Résultat d'analyse</span>
    <span class="result-label" id="r-label">—</span>
  </div>
  <div class="score-section">
    <div class="score-row">
      <span class="score-value" id="r-score">—</span>
      <span class="score-desc">Score de gravité<br>0.0 — 1.0</span>
    </div>
    <div class="gauge-track">
      <div class="gauge-fill" id="r-gauge" style="width:0%"></div>
    </div>
  </div>
  <div class="details-grid">
    <div class="detail-cell">
      <div class="detail-key">Détections</div>
      <div class="detail-val" id="r-det">—</div>
    </div>
    <div class="detail-cell">
      <div class="detail-key">Confiance max</div>
      <div class="detail-val" id="r-conf">—</div>
    </div>
    <div class="detail-cell">
      <div class="detail-key">Fill ratio</div>
      <div class="detail-val" id="r-fill">—</div>
    </div>
  </div>
  <div class="model-row">
    <span class="model-dot"></span>
    <span id="r-model">—</span>
  </div>
</div>

<script>
  const dropZone    = document.getElementById('drop-zone');
  const fileInput   = document.getElementById('file-input');
  const previewWrap = document.getElementById('preview-wrap');
  const previewImg  = document.getElementById('preview-img');
  const removeBtn   = document.getElementById('remove-btn');
  const analyzeBtn  = document.getElementById('analyze-btn');
  const loader      = document.getElementById('loader');
  const errorBox    = document.getElementById('error-box');
  const resultCard  = document.getElementById('result-card');
  let selectedFile  = null;

  function scoreColor(s) {
    if (s < 0.20) return '#a3e635';
    if (s < 0.45) return '#86efac';
    if (s < 0.65) return '#fbbf24';
    if (s < 0.85) return '#f97316';
    return '#f87171';
  }

  function showPreview(file) {
    selectedFile = file;
    previewImg.src = URL.createObjectURL(file);
    previewWrap.style.display = 'block';
    analyzeBtn.style.display  = 'block';
    resultCard.style.display  = 'none';
    errorBox.style.display    = 'none';
  }

  fileInput.addEventListener('change', e => {
    if (e.target.files[0]) showPreview(e.target.files[0]);
  });

  dropZone.addEventListener('dragover', e => { e.preventDefault(); dropZone.classList.add('drag-over'); });
  dropZone.addEventListener('dragleave', () => dropZone.classList.remove('drag-over'));
  dropZone.addEventListener('drop', e => {
    e.preventDefault(); dropZone.classList.remove('drag-over');
    const f = e.dataTransfer.files[0];
    if (f && f.type.startsWith('image/')) showPreview(f);
  });

  removeBtn.addEventListener('click', () => {
    selectedFile = null;
    fileInput.value = '';
    previewWrap.style.display = 'none';
    analyzeBtn.style.display  = 'none';
    resultCard.style.display  = 'none';
    errorBox.style.display    = 'none';
  });

  analyzeBtn.addEventListener('click', async () => {
    if (!selectedFile) return;
    analyzeBtn.disabled      = true;
    loader.style.display     = 'flex';
    resultCard.style.display = 'none';
    errorBox.style.display   = 'none';

    const fd = new FormData();
    fd.append('file', selectedFile);

    try {
      const res  = await fetch('/analyze', { method: 'POST', body: fd });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Erreur serveur');

      const score = data.score_gravite;
      const color = scoreColor(score);

      document.getElementById('r-label').textContent = data.label;
      document.getElementById('r-label').style.color = color;
      document.getElementById('r-score').textContent = score.toFixed(3);
      document.getElementById('r-score').style.color = color;

      const gauge = document.getElementById('r-gauge');
      gauge.style.width      = (score * 100).toFixed(1) + '%';
      gauge.style.background = color;

      document.getElementById('r-det').textContent  = data.details.num_detections;
      document.getElementById('r-conf').textContent = (data.details.max_confidence * 100).toFixed(1) + '%';
      document.getElementById('r-fill').textContent = (data.details.fill_ratio * 100).toFixed(1) + '%';
      document.getElementById('r-model').textContent= data.details.model_used;

      resultCard.style.display = 'block';
    } catch(err) {
      errorBox.textContent   = '⚠ ' + err.message;
      errorBox.style.display = 'block';
    } finally {
      analyzeBtn.disabled  = false;
      loader.style.display = 'none';
    }
  });
</script>
</body>
</html>"""
    return html, 200, {"Content-Type": "text/html; charset=utf-8"}


@app.route("/health", methods=["GET"])
def health():
    return jsonify({"status": "ok", "model": MODEL_LABEL}), 200


@app.route("/analyze", methods=["POST"])
def analyze():
    """
    Analyse une image et retourne le score de gravité de la poubelle.

    Paramètre form-data :
        file : fichier image (JPEG, PNG, WebP …)

    Réponse 200 :
    {
        "detected":      bool,
        "score_gravite": float,   // 0.0 – 1.0
        "label":         str,
        "details": {
            "num_detections":  int,
            "max_confidence":  float,
            "fill_ratio":      float,
            "model_used":      str
        }
    }
    """
    image = _image_from_request()
    if image is None:
        return jsonify({"error": "Aucun fichier image fourni (champ 'file' manquant)."}), 400

    img_w, img_h = image.size

    try:
        detections = _run_yolo(image)
    except Exception as exc:
        log.exception("Erreur lors de l'inférence YOLO")
        return jsonify({"error": f"Erreur inférence : {str(exc)}"}), 500

    result = _compute_score(detections, img_w, img_h)
    detected = result["num_detections"] > 0

    return jsonify({
        "detected":      detected,
        "score_gravite": result["score_gravite"],
        "label":         result["label"],
        "details": {
            "num_detections": result["num_detections"],
            "max_confidence": result["max_confidence"],
            "fill_ratio":     result["fill_ratio"],
            "model_used":     MODEL_LABEL,
        },
    }), 200


# ─── Entrée ───────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    port = int(os.getenv("PORT", 5001))
    debug = os.getenv("FLASK_DEBUG", "false").lower() == "true"
    log.info("Démarrage HYSACAM YOLO Service sur le port %d", port)
    app.run(host="0.0.0.0", port=port, debug=debug)