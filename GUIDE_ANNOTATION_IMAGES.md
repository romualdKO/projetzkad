# 📝 Guide d'Annotation - Dataset Marchés CI

## 🎯 Objectif

Créer un dataset annoté de **1000-5000 images** pour entraîner YOLOv5 à détecter objects dans les marchés ivoiriens.

---

## 📸 Étape 1 : Collecte d'Images

### Matériel Nécessaire

- **Smartphone** (recommandé : caméra ≥ 12MP)
- **Ou caméra vidéo** (extraire images ensuite)
- **Ou caméras de surveillance** (si accès autorisé)

### Où Prendre les Photos

**Marchés Cibles** :

- ✅ Marché d'Adjamé (Abidjan)
- ✅ Marché de Treichville
- ✅ Marché de Cocody
- ✅ Marché de Yopougon
- ✅ Marché de Koumassi

**Zones à Photographier** :

1. **Entrées/Sorties** : Flux de personnes
2. **Allées principales** : Circulation dense
3. **Points de vente** : Étals, commerçants
4. **Zones de chargement** : Véhicules, chariots
5. **Zones critiques** : Goulets d'étranglement

### Quand Prendre les Photos

| Moment    | Horaire | Intérêt                            |
| --------- | ------- | ---------------------------------- |
| **Matin** | 6h-10h  | Arrivée marchandises, installation |
| **Midi**  | 12h-14h | Pic de fréquentation clients       |
| **Soir**  | 17h-19h | Rush avant fermeture               |

**Jours variés** :

- Lundi-Vendredi (normal)
- Samedi (forte affluence)
- Veille de fêtes (extrême)

### Comment Prendre les Photos

**Angles recommandés** :

```
Vue Élevée (Recommandé)    Vue Oblique (OK)        Vue Horizontal (Éviter)
      │                          ╱                         ─
      │                        ╱                        ─────
    ╱─┴─╲                    ╱                       ─────────
   (Caméra)               (Caméra)                  (Caméra)

   Hauteur: 3-5m          Hauteur: 2-3m           Hauteur: 1.5m
   Angle: 60-90°          Angle: 45°              Angle: 0°
   ✅ Meilleur            ✅ Acceptable            ⚠️ Difficile
```

**Conseils** :

- ✅ Hauteur minimale : 2 mètres (sur échelle, toit, etc.)
- ✅ Capturer plusieurs personnes par image
- ✅ Varier la densité (foule vs vide)
- ✅ Différentes conditions lumière
- ❌ Éviter photos floues
- ❌ Éviter contre-jour extrême
- ❌ Éviter zoom excessif

### Quantité

**Objectif minimum** :

- 1000 images pour début
- 3000 images pour bon modèle
- 5000+ images pour excellent modèle

**Astuce vidéo** :

```bash
# Extraire 1 image toutes les 2 secondes d'une vidéo
ffmpeg -i video_marche.mp4 -vf fps=0.5 img_%04d.jpg
```

---

## 🏷️ Étape 2 : Annotation avec LabelImg

### Installation LabelImg

**Windows** :

```bash
pip install labelImg
labelImg
```

**Linux/Mac** :

```bash
pip install labelImg
labelimg
```

### Configuration Initiale

1. **Ouvrir LabelImg**
2. **Menu** → Cliquer "PascalVOC" → Changer en **"YOLO"**
3. **Open Dir** : Sélectionner dossier avec images
4. **Change Save Dir** : Sélectionner dossier pour labels

### Classes à Annoter

| Classe           | Raccourci | Description            |
| ---------------- | --------- | ---------------------- |
| **personne**     | 1         | Toute personne visible |
| **vehicle**     | 2         | Moto, taxi, camion     |
| **etal**         | 3         | Stand de marché        |
| **chariot**      | 4         | Brouette, chariot      |
| **obstacle**     | 5         | Colis, marchandises    |
| **voie_bloquee** | 6         | Passage obstrué        |
| **zone_dense**   | 7         | Groupe >10 personnes   |

### Processus d'Annotation

**Pour CHAQUE image** :

1. **Créer boîte** : Clic "Create RectBox" ou touche `W`
2. **Dessiner** : Cliquer-glisser autour de l'objet
3. **Choisir classe** : Sélectionner dans la liste
4. **Répéter** : Pour chaque object dans l'image
5. **Sauvegarder** : `Ctrl+S` ou bouton "Save"
6. **Image suivante** : `D` ou bouton "Next Image"

**Interface LabelImg** :

```
┌─────────────────────────────────────────────────┐
│ File  Edit  View  Help                          │
├─────────────────────────────────────────────────┤
│ [Open] [OpenDir] [ChangeDir] [Save] [Create]   │
├────────────────┬────────────────────────────────┤
│                │  Image List:                   │
│                │  ☑ image_001.jpg               │
│                │  ☐ image_002.jpg               │
│  [IMAGE ICI]   │  ☐ image_003.jpg               │
│                │                                │
│                │  Classes:                      │
│                │  • personne                    │
│                │  • vehicle                    │
│                │  • etal                        │
│                │  ...                           │
└────────────────┴────────────────────────────────┘
```

### Règles d'Annotation Importantes

#### ✅ BIEN Annoter

1. **Boîte ajustée** : Englober tout l'objet, pas trop large

```
❌ Trop large           ✅ Ajusté              ❌ Trop serré
┌─────────────┐        ┌──────────┐          ┌───────┐
│             │        │ [Person] │          │[Perso]│
│  [Person]   │        │          │          │       │
│             │        │          │          └───────┘
└─────────────┘        └──────────┘
```

2. **Objects partiels** : Annoter même si partiellement visible

```
Image ┃                    ✅ Annoter quand même
      ┃  [Pers]           [Person]
      ┃   │               └──────┘
      ┃   │            ╱
──────┃───┘        ╱
      ┃        ╱
Bord  ┃    ╱
```

3. **Objects occultés** : Annoter si >30% visible

```
[Person1]  ← Devant (visible)
   │││
   │││  [Person2] ← Derrière (>50% caché)
   │││     ✅ Annoter quand même
```

#### ❌ NE PAS Annoter

1. **Trop flou** : Si object non reconnaissable
2. **Trop petit** : Si <10 pixels (impossible à détecter)
3. **Hors cadre** : Si <20% de l'objet visible

### Classes Spécifiques - Détails

#### 1. Personne

- Inclure : Piétons, clients, commerçants, agents
- Même si dos tourné, accroupi, assis
- Minimum : Tête + torse visible

#### 2. Véhicule

- Motos (y compris motos-taxis)
- Taxis (compteurs jaunes/orange)
- Camions de livraison
- Vélos, tricycles
- Voitures personnelles

#### 3. Étal

- Stands de marché couverts
- Boutiques ouvertes
- Tables de vente
- Ne pas confondre avec marchandises seules

#### 4. Chariot

- Brouettes
- Chariots à bras (poussette)
- Disables (pour colis)
- Caddie de marché

#### 5. Obstacle

- Colis empilés bloquant passage
- Cartons au sol
- Sacs/marchandises non rangés
- Tout object gênant circulation

#### 6. Voie Bloquée

- Passage complètement obstrué
- Accumulation objects/personnes
- Zone impraticable
- Annoter la zone entière

#### 7. Zone Dense

- Groupe compact >10 personnes
- Densité >10 pers/m²
- Englober tout le groupe
- Utile pour détection encombrement

---

## 📁 Étape 3 : Organization du Dataset

### Structure de Dossiers

```
dataset_marches_ci/
│
├── images/                    # TOUTES les images
│   ├── adjame_001.jpg
│   ├── adjame_002.jpg
│   ├── treichville_001.jpg
│   └── ...
│
├── labels/                    # TOUS les labels
│   ├── adjame_001.txt
│   ├── adjame_002.txt
│   ├── treichville_001.txt
│   └── ...
│
├── train/                     # 70% des données
│   ├── images/
│   │   ├── adjame_001.jpg
│   │   └── ...
│   └── labels/
│       ├── adjame_001.txt
│       └── ...
│
├── val/                       # 20% des données
│   ├── images/
│   │   ├── adjame_050.jpg
│   │   └── ...
│   └── labels/
│       ├── adjame_050.txt
│       └── ...
│
└── test/                      # 10% des données
    ├── images/
    │   ├── adjame_090.jpg
    │   └── ...
    └── labels/
        ├── adjame_090.txt
        └── ...
```

### Script de Répartition Automatique

**Fichier : `split_dataset.py`**

```python
import random
import shutil
from pathlib import Path

# Configuration
DATASET_ROOT = Path("dataset_marches_ci")
IMAGES_DIR = DATASET_ROOT / "images"
LABELS_DIR = DATASET_ROOT / "labels"

TRAIN_RATIO = 0.7
VAL_RATIO = 0.2
TEST_RATIO = 0.1

# Créer dossiers
for split in ["train", "val", "test"]:
    (DATASET_ROOT / split / "images").mkdir(parents=True, exist_ok=True)
    (DATASET_ROOT / split / "labels").mkdir(parents=True, exist_ok=True)

# Lister toutes les images
images = list(IMAGES_DIR.glob("*.jpg")) + list(IMAGES_DIR.glob("*.png"))
random.shuffle(images)

# Calculer indices de séparation
n_train = int(len(images) * TRAIN_RATIO)
n_val = int(len(images) * VAL_RATIO)

train_images = images[:n_train]
val_images = images[n_train : n_train + n_val]
test_images = images[n_train + n_val :]


# Function de copie
def copy_files(image_list, split):
    for img_path in image_list:
        label_path = LABELS_DIR / (img_path.stem + ".txt")

        # Copier image
        shutil.copy(img_path, DATASET_ROOT / split / "images" / img_path.name)

        # Copier label (si existe)
        if label_path.exists():
            shutil.copy(label_path, DATASET_ROOT / split / "labels" / label_path.name)


# Copier fichiers
print(f"📦 Train: {len(train_images)} images")
copy_files(train_images, "train")

print(f"📦 Val: {len(val_images)} images")
copy_files(val_images, "val")

print(f"📦 Test: {len(test_images)} images")
copy_files(test_images, "test")

print("✅ Dataset réparti avec succès!")
```

**Exécution** :

```bash
python split_dataset.py
```

---

## 🔍 Étape 4 : Vérification du Dataset

### Statistiques du Dataset

**Script : `check_dataset.py`**

```python
from collections import Counter
from pathlib import Path

DATASET_ROOT = Path("dataset_marches_ci")

# Compter images et labels
for split in ["train", "val", "test"]:
    images = list((DATASET_ROOT / split / "images").glob("*"))
    labels = list((DATASET_ROOT / split / "labels").glob("*.txt"))

    print(f"\n{split.upper()}:")
    print(f"  Images: {len(images)}")
    print(f"  Labels: {len(labels)}")

    # Analyzer classes
    class_counts = Counter()
    for label_file in labels:
        with open(label_file) as f:
            for line in f:
                class_id = int(line.split()[0])
                class_counts[class_id] += 1

    print("  Distribution classes:")
    class_names = ["personne", "vehicle", "etal", "chariot", "obstacle", "voie_bloquee", "zone_dense"]
    for cls_id, count in sorted(class_counts.items()):
        print(f"    {class_names[cls_id]}: {count}")
```

### Visualizer Annotations

**Script : `visualize.py`**

```python

import cv2

# Charger image et label
img_path = "dataset_marches_ci/train/images/adjame_001.jpg"
label_path = "dataset_marches_ci/train/labels/adjame_001.txt"

img = cv2.imread(img_path)
h, w = img.shape[:2]

# Classes et couleurs
classes = ["personne", "vehicle", "etal", "chariot", "obstacle", "voie_bloquee", "zone_dense"]
colors = [(0, 255, 0), (255, 0, 0), (0, 0, 255), (255, 255, 0), (255, 0, 255), (255, 128, 0), (128, 0, 255)]

# Dessiner boîtes
with open(label_path) as f:
    for line in f:
        cls, x, y, width, height = map(float, line.split())
        cls = int(cls)

        # Convertir coordonnées YOLO → pixels
        x1 = int((x - width / 2) * w)
        y1 = int((y - height / 2) * h)
        x2 = int((x + width / 2) * w)
        y2 = int((y + height / 2) * h)

        # Dessiner
        cv2.rectangle(img, (x1, y1), (x2, y2), colors[cls], 2)
        cv2.putText(img, classes[cls], (x1, y1 - 10), cv2.FONT_HERSHEY_SIMPLEX, 0.5, colors[cls], 2)

# Afficher
cv2.imshow("Annotations", img)
cv2.waitKey(0)
cv2.destroyAllWindows()
```

---

## ⚠️ Erreurs Courantes à Éviter

### 1. Format YOLO Incorrect

❌ **Mauvais** :

```
0 100 150 50 80  # Coordonnées en pixels
```

✅ **Correct** :

```
0 0.5 0.3 0.1 0.15  # Coordonnées normalisées (0-1)
```

### 2. Nom Fichier Différent

❌ Image : `adjame_001.jpg` | Label : `adjame_01.txt`  
✅ Image : `adjame_001.jpg` | Label : `adjame_001.txt`

### 3. Classes Manquantes

Si LabelImg ne montre pas toutes les classes :

1. Créer fichier `classes.txt` dans dossier images
2. Contenu :

```
personne
vehicle
etal
chariot
obstacle
voie_bloquee
zone_dense
```

### 4. Boîtes Hors Limites

Coordonnées doivent être entre 0 et 1 :

```python
# Vérifier labels
with open("label.txt") as f:
    for line in f:
        _, x, y, w, h = map(float, line.split())
        assert 0 <= x <= 1 and 0 <= y <= 1
        assert 0 <= w <= 1 and 0 <= h <= 1
```

---

## 📊 Objectifs de Qualité

### Dataset Minimum Viable

- ✅ 1000 images annotées
- ✅ 70/20/10 split
- ✅ Toutes les classes représentées (min 50 instances/classe)
- ✅ Variété conditions (lumière, angle, densité)

### Dataset de Production

- ✅ 3000-5000 images annotées
- ✅ >200 instances par classe
- ✅ Multiple marchés
- ✅ Multiple jours/heures
- ✅ Conditions météo variées

---

## 🚀 Prochaine Étape

Une fois l'annotation terminée :

1. ✅ Vérifier structure dossiers
2. ✅ Lancer `check_dataset.py`
3. ✅ Visualizer quelques examples
4. 🚀 **Entraîner le modèle** (voir `GUIDE_ENTRAINEMENT.md`)

---

**Bon courage pour l'annotation ! 💪**

_Temps estimé : 2-5 secondes par image × 1000 images = 1-2 heures de travail_
