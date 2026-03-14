# 🚀 Guide d'Entraînement - Modèle YOLOv5 Marchés CI

## 📋 Prérequis

Avant de commencer l'entraînement, vérifiez que vous avez :

- ✅ Dataset annoté (1000+ images)
- ✅ Structure de dossiers correcte
- ✅ Python 3.8+ installé
- ✅ PyTorch installé
- ✅ YOLOv5 cloné/téléchargé

---

## 🔧 Étape 1 : Vérification de l'Environnement

### Installer les Dépendances

```bash
cd yolov5
pip install -r requirements.txt
```

### Vérifier PyTorch

```bash
python -c "import torch; print(f'PyTorch: {torch.__version__}'); print(f'CUDA: {torch.cuda.is_available()}')"
```

**Sortie attendue** :

```
PyTorch: 2.9.1+cpu (ou +cu118 si GPU)
CUDA: False (ou True si GPU disponible)
```

### Vérifier Dataset

```bash
python check_dataset.py
```

**Structure attendue** :

```
dataset_marches_ci/
├── train/
│   ├── images/ (700+ images)
│   └── labels/ (700+ fichiers .txt)
├── val/
│   ├── images/ (200+ images)
│   └── labels/ (200+ fichiers .txt)
└── test/
    ├── images/ (100+ images)
    └── labels/ (100+ fichiers .txt)
```

---

## 🎯 Étape 2 : Configuration de l'Entraînement

### Fichier de Configuration : marches_ci.yaml

Le fichier `data/marches_ci.yaml` doit contenir :

```yaml
path: ../dataset_marches_ci
train: train/images
val: val/images
test: test/images

nc: 7
names: ["personne", "vehicle", "etal", "chariot", "obstacle", "voie_bloquee", "zone_dense"]
```

### Paramètres d'Entraînement Expliqués

| Paramètre    | Valeur          | Signification                               |
| ------------ | --------------- | ------------------------------------------- |
| `--img`      | 640             | Taille des images (640x640 pixels)          |
| `--batch`    | 16              | Nombre d'images par lot (ajuster selon RAM) |
| `--epochs`   | 100             | Nombre de passages completes sur le dataset  |
| `--data`     | marches_ci.yaml | Fichier de configuration du dataset         |
| `--weights`  | yolov5s.pt      | Modèle pré-entraîné de départ               |
| `--name`     | marches_ci_v1   | Nom de l'expérience                         |
| `--cache`    |                 | Mise en cache des images (plus rapide)      |
| `--patience` | 10              | Arrêt si pas d'amélioration après 10 epochs |

---

## 🏃 Étape 3 : Lancement de l'Entraînement

### Option 1 : CPU (Ordinateur Standard)

```bash
python train.py \
  --img 640 \
  --batch 8 \
  --epochs 100 \
  --data data/marches_ci.yaml \
  --weights yolov5s.pt \
  --name marches_ci_cpu \
  --cache \
  --patience 10
```

**Temps estimé** : 6-12 heures

### Option 2 : GPU (Ordinateur avec Carte Graphique)

```bash
python train.py \
  --img 640 \
  --batch 16 \
  --epochs 100 \
  --data data/marches_ci.yaml \
  --weights yolov5s.pt \
  --name marches_ci_gpu \
  --cache \
  --device 0 \
  --patience 10
```

**Temps estimé** : 1-3 heures (GTX 1650+)

### Option 3 : Multi-GPU

```bash
python -m torch.distributed.run \
  --nproc_per_node 2 \
  train.py \
  --img 640 \
  --batch 32 \
  --epochs 100 \
  --data data/marches_ci.yaml \
  --weights yolov5s.pt \
  --name marches_ci_multigpu \
  --cache \
  --device 0,1
```

### Option 4 : Google Colab (Gratuit!)

```python
# Dans un notebook Colab
!git clone https://github.com/ultralytics/yolov5
%cd yolov5
!pip install -r requirements.txt

# Upload votre dataset
from google.colab import drive
drive.mount('/content/drive')

# Entraînement
!python train.py \
  --img 640 \
  --batch 16 \
  --epochs 100 \
  --data /content/drive/MyDrive/marches_ci.yaml \
  --weights yolov5s.pt \
  --name marches_ci_colab \
  --cache
```

---

## 📊 Étape 4 : Comprendre les Résultats

### Logs d'Entraînement

Pendant l'entraînement, vous verrez :

```
Epoch GPU_mem  box_loss  obj_loss  cls_loss  Instances  Size
1/100   1.2G   0.0845    0.0512    0.0234      128      640
2/100   1.2G   0.0742    0.0445    0.0201      142      640
3/100   1.2G   0.0698    0.0421    0.0189      135      640
...
```

**Interprétation** :

- `box_loss` : Erreur sur position des boîtes (doit diminuer)
- `obj_loss` : Erreur sur présence d'objet (doit diminuer)
- `cls_loss` : Erreur sur classification (doit diminuer)
- Les 3 doivent **diminuer progressivement**

### Résultats Finaux

À la fin, vous verrez :

```
Results:
                 Class     Images  Instances          P          R      mAP50   mAP50-95
                   all        200       2847      0.721      0.685      0.698      0.452
              personne        200       1523      0.812      0.756      0.801      0.523
              vehicle        200        234      0.745      0.689      0.723      0.461
                  etal        200        456      0.678      0.623      0.654      0.398
               chariot        200        189      0.632      0.598      0.612      0.367
              obstacle        200        267      0.589      0.542      0.571      0.321
         voie_bloquee         200         98      0.724      0.678      0.701      0.445
           zone_dense         200         80      0.765      0.710      0.743      0.452
```

**Métriques Clés** :

- **P (Precision)** : % de détections correctes
  - Cible : > 70%
  - Si trop bas : Trop de fausses détections

- **R (Recall)** : % d'objets réels détectés
  - Cible : > 70%
  - Si trop bas : Objects manqués

- **mAP50** : Précision moyenne @ IoU=0.5
  - Cible : > 65%
  - Métrique principale

- **mAP50-95** : Précision moyenne @ IoU=0.5:0.95
  - Cible : > 45%
  - Plus stricte

### Fichiers Générés

Tous les fichiers sont dans `runs/train/marches_ci_v1/` :

```
runs/train/marches_ci_v1/
├── weights/
│   ├── best.pt          ← 🏆 MEILLEUR MODÈLE (à utiliser)
│   └── last.pt          ← Dernier epoch
├── results.png          ← Graphiques d'entraînement
├── confusion_matrix.png ← Matrice de confusion
├── F1_curve.png         ← Courbe F1
├── PR_curve.png         ← Courbe Precision-Recall
├── P_curve.png          ← Courbe de précision
├── R_curve.png          ← Courbe de rappel
└── results.csv          ← Résultats détaillés
```

---

## 📈 Étape 5 : Analyze des Résultats

### Graphique results.png

```
     Loss                          Metrics
     │                             │
0.10 ├─╲                      1.0 ├────╱
     │   ╲                         │   ╱
0.08 │    ╲___                 0.8 │  ╱
     │        ╲___                  │ ╱
0.06 │            ╲___          0.6 ├╱
     │                ╲___          │
0.04 │                    ╲___  0.4 │
     │                        ╲     │
0.02 │                         ╲0.2 │
     │                          ╲   │
0.00 └─────────────────────────╲ 0.0└─────────────────────────
     0    25    50    75   100      0    25    50    75   100
            Epochs                           Epochs
```

**Signaux positifs** :

- ✅ Pertes diminuent régulièrement
- ✅ mAP augmente
- ✅ Pas d'oscillations extrêmes

**Signaux négatifs** :

- ❌ Pertes stagnent ou augmentent → Overfitting
- ❌ mAP plafonne rapidement → Dataset trop petit
- ❌ Oscillations importantes → Learning rate trop élevé

### Matrice de Confusion

```
                Prédictions
              P  V  E  C  O  VB ZD
         P  812  5  2  1  0  0  0
         V   3 234 0  0  0  0  0
    V    E   8  0 456 2  1  0  0
    r    C   2  0  3 189 0  0  0
    a    O   5  0  2  0 267 1  0
    i    VB  1  0  0  0  0 98  0
    t    ZD  0  0  0  0  0  0 80
    é
```

**Lecture** :

- Diagonal : Bonnes détections
- Hors diagonal : Confusions

**Example** : 8 étals détectés comme personnes → Revoir annotations

---

## 🧪 Étape 6 : Validation du Modèle

### Test sur Images de Validation

```bash
python val.py \
  --weights runs/train/marches_ci_v1/weights/best.pt \
  --data data/marches_ci.yaml \
  --img 640 \
  --task val
```

### Test sur Nouvelles Images

```bash
python detect.py \
  --weights runs/train/marches_ci_v1/weights/best.pt \
  --source test_images/ \
  --conf 0.35 \
  --save-txt \
  --save-conf
```

**Résultats** dans `runs/detect/exp/` :

- Images avec détections dessinées
- Fichiers `.txt` avec coordonnées

### Test Vidéo

```bash
python detect.py \
  --weights runs/train/marches_ci_v1/weights/best.pt \
  --source test_video.mp4 \
  --conf 0.35
```

### Test Webcam

```bash
python detect.py \
  --weights runs/train/marches_ci_v1/weights/best.pt \
  --source 0 \
  --conf 0.35
```

---

## 🔧 Étape 7 : Optimization et Amélioration

### Si Précision Trop Basse (< 60%)

**Solutions** :

1. **Plus de données**
   - Objectif : 3000+ images
   - Varier conditions

2. **Vérifier annotations**
   - Visualizer avec `visualize.py`
   - Corriger erreurs

3. **Augmenter epochs**

   ```bash
   --epochs 150
   ```

4. **Modèle plus gros**

   ```bash
   --weights yolov5m.pt # Au lieu de yolov5s.pt
   ```

5. **Hyperparamètres**
   ```bash
   --hyp data/hyps/hyp.scratch-low.yaml
   ```

### Si Overfitting (Train > Val)

**Solutions** :

1. **Data Augmentation**

   ```bash
   --hyp data/hyps/hyp.scratch-high.yaml # Plus d'augmentation
   ```

2. **Dropout**
   Modifier `models/yolov5s.yaml` : ajouter dropout

3. **Plus de données**
   Toujours la meilleure solution

4. **Early Stopping**
   ```bash
   --patience 5 # Arrêter plus tôt
   ```

### Si Trop Lent

**Solutions** :

1. **Réduire batch size**

   ```bash
   --batch 8 # Au lieu de 16
   ```

2. **Modèle plus petit**

   ```bash
   --weights yolov5n.pt # YOLOv5 nano
   ```

3. **Résolution inférieure**

   ```bash
   --img 416 # Au lieu de 640
   ```

4. **Utiliser GPU** ou **Google Colab**

---

## 🎯 Étape 8 : Déploiement dans ZKA

### Copier le Modèle

```bash
# Copier best.pt vers webapp
cp runs/train/marches_ci_v1/weights/best.pt webapp/models/marches_ci_best.pt
```

### Modifier backend/main.py

```python
# Ancienne ligne
MODEL_PATH = YOLOV5_ROOT / "yolov5s.pt"

# Nouvelle ligne
MODEL_PATH = YOLOV5_ROOT / "webapp" / "models" / "marches_ci_best.pt"
```

### Adapter les Classes

```python
# Anciennes classes (COCO 80 classes)
CLASS_NAMES_FR = {
    "person": "personne",
    "car": "voiture",
    # ... 80 classes
}

# Nouvelles classes (7 classes marchés)
CLASS_NAMES_FR = {
    "personne": "personne",
    "vehicle": "véhicule",
    "etal": "étal",
    "chariot": "chariot",
    "obstacle": "obstacle",
    "voie_bloquee": "voie bloquée",
    "zone_dense": "zone dense",
}
```

### Tester

```bash
cd webapp/backend
python main.py
```

Ouvrir http://localhost:8001 et tester avec webcam !

---

## 📊 Benchmarks Attendus

### Objectifs Réalistes

| Métrique          | Minimum | Bon    | Excellent |
| ----------------- | ------- | ------ | --------- |
| **mAP50**         | 60%     | 70%    | 80%+      |
| **Précision**     | 65%     | 75%    | 85%+      |
| **Rappel**        | 65%     | 75%    | 85%+      |
| **Vitesse (CPU)** | 5 FPS   | 10 FPS | 15 FPS    |
| **Vitesse (GPU)** | 30 FPS  | 50 FPS | 100 FPS   |

### Comparison Modèles

| Modèle  | Taille | mAP50 | Vitesse CPU | Vitesse GPU |
| ------- | ------ | ----- | ----------- | ----------- |
| YOLOv5n | 1.9M   | 60%   | 15 FPS      | 120 FPS     |
| YOLOv5s | 7.2M   | 70%   | 10 FPS      | 80 FPS      |
| YOLOv5m | 21M    | 75%   | 5 FPS       | 50 FPS      |
| YOLOv5l | 46M    | 78%   | 2 FPS       | 30 FPS      |

**Recommendation** : YOLOv5s pour équilibre précision/vitesse

---

## 🐛 Dépannage

### Erreur : CUDA out of memory

**Solution** :

```bash
--batch 8 # Réduire batch size
# Ou
--img 416 # Réduire résolution
```

### Erreur : Dataset not found

**Solution** :

```bash
# Vérifier chemin dans marches_ci.yaml
path: ../dataset_marches_ci # Relatif à yolov5/
```

### Performances Médiocres

**Checklist** :

- [ ] Dataset >1000 images ?
- [ ] Annotations correctes ?
- [ ] Toutes classes représentées ?
- [ ] Variété de conditions ?
- [ ] Epochs suffisants (100+) ?
- [ ] Modèle adapté (yolov5s minimum) ?

---

## 🚀 Prochaines Étapes

1. ✅ Entraîner modèle
2. ✅ Valider résultats (mAP > 65%)
3. ✅ Tester sur vidéos réelles
4. ✅ Intégrer dans ZKA
5. 🎯 **Déployer sur le terrain !**

---

**Bon entraînement ! 💪🚀**

_Questions ? Consultez [TROUBLESHOOTING.md](webapp/TROUBLESHOOTING.md)_
