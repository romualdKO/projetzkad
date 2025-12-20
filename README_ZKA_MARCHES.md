# 🏪 ZKA Marchés CI - Gestion Intelligente des Flux

## 🇨🇮 Vision du Project

**ZKA Marchés** est une solution d'Intelligence Artificielle développée pour résoudre un problème réel en Côte d'Ivoire : la **gestion des flux de personnes dans les grands marchés d'Abidjan** (Adjamé, Treichville, Cocody, Yopougon).

Chaque jour, des **centaines de milliers de personnes** transitent par ces marchés, générant des risques de bousculades, d'accidents et d'encombrement. ZKA Marchés utilize la **détection d'objets par Deep Learning** pour comptabiliser en temps réel les personnes, véhicules et obstacles, et générer des alertes préventives.

---

## 🎯 Problème Résolu

### Défis Actuels

- **Surpopulation** : Jusqu'à 50 000+ personnes/jour
- **Accidents** : Bousculades, collisions véhicules-piétons
- **Congestion** : Voies d'accès bloquées
- **Manque de données** : Pas de statistiques pour planification
- **Sécurité** : Évacuation impossible en cas d'urgence

### Solution ZKA

- ✅ **Comptage temps réel** : Personnes, véhicules, densité
- ✅ **Alertes automatiques** : Encombrement, voies bloquées
- ✅ **Dashboard interactif** : Visualization en direct
- ✅ **Statistiques** : Heures de pointe, tendances
- ✅ **Prévention** : Intervention avant incident

---

## 🚀 Technologies Utilisées

### Architecture

```
📹 Caméras IP (RTSP)
      ↓
🖥️ Serveur (YOLOv5 Custom)
      ↓
🌐 WebApp (FastAPI + React)
      ↓
📊 Dashboard Temps Réel
```

### Stack Technique

**IA / Deep Learning** :

- YOLOv5 (Ultralytics) - Détection d'objets
- PyTorch - Framework deep learning
- OpenCV - Traitement d'images
- Modèle custom 7 classes (entraîné sur marchés CI)

**Backend** :

- FastAPI - API REST haute performance
- Uvicorn - Serveur ASGI
- WebSocket - Communication temps réel
- Python 3.8+

**Frontend** :

- HTML5 + TailwindCSS
- JavaScript (Vanilla)
- Chart.js - Visualizations

**Matériel** :

- Caméras IP PoE 1080p
- Serveur PC (i5, 16GB RAM) ou GPU
- Switch PoE

---

## 📁 Structure du Project

```
yolov5/
│
├── webapp/                                # Application web ZKA
│   ├── backend/
│   │   └── main.py                        # API FastAPI
│   ├── static/
│   │   ├── index.html                     # Interface utilisateur
│   │   └── app.js                         # Logique frontend
│   ├── models/
│   │   └── marches_ci_best.pt             # Modèle entraîné (à créer)
│   │
│   ├── CAS_USAGE_MARCHES_CI.md            # 🏪 Documentation cas d'usage
│   └── PLAN_DEPLOIEMENT_MARCHES.md        # 📋 Roadmap et budget
│
├── data/
│   └── marches_ci.yaml                    # 🎯 Config dataset custom
│
├── dataset_marches_ci/                    # 📸 Dataset annoté (à créer)
│   ├── train/
│   │   ├── images/
│   │   └── labels/
│   ├── val/
│   └── test/
│
├── GUIDE_ANNOTATION_IMAGES.md             # 🏷️ Guide LabelImg
├── GUIDE_ENTRAINEMENT.md                  # 🚀 Guide entraînement
│
├── train.py                               # Script entraînement YOLOv5
├── detect.py                              # Script détection
└── val.py                                 # Script validation
```

---

## 🏁 Démarrage Rapide

### 1️⃣ Installation

```bash
# Cloner le project
git clone https://github.com/ultralytics/yolov5.git
cd yolov5

# Installer dépendances
pip install -r requirements.txt
pip install fastapi uvicorn websockets

# Télécharger modèle pré-entraîné (temporaire)
wget https://github.com/ultralytics/yolov5/releases/download/v7.0/yolov5s.pt
```

### 2️⃣ Créer le Dataset

**Voir guide complete** : [GUIDE_ANNOTATION_IMAGES.md](GUIDE_ANNOTATION_IMAGES.md)

1. **Collecter photos** : 1000+ images de marchés ivoiriens
2. **Annoter avec LabelImg** : Dessiner boîtes, étiqueter classes
3. **Organizer** : Split train/val/test (70/20/10)

**Classes à détecter** :

- `personne` - Piétons, clients, commerçants
- `vehicle` - Motos, taxis, camions
- `etal` - Stands de marché
- `chariot` - Brouettes, chariots
- `obstacle` - Marchandises bloquant passage
- `voie_bloquee` - Passage obstrué
- `zone_dense` - Concentration >10 pers/m²

### 3️⃣ Entraîner le Modèle

**Voir guide complete** : [GUIDE_ENTRAINEMENT.md](GUIDE_ENTRAINEMENT.md)

```bash
# Entraînement (CPU)
python train.py \
  --img 640 \
  --batch 8 \
  --epochs 100 \
  --data data/marches_ci.yaml \
  --weights yolov5s.pt \
  --name marches_ci_v1 \
  --cache

# Résultat : runs/train/marches_ci_v1/weights/best.pt
```

**Objectif** : mAP@0.5 > 65%

### 4️⃣ Lancer l'Application

```bash
# Copier modèle entraîné
cp runs/train/marches_ci_v1/weights/best.pt webapp/models/marches_ci_best.pt

# Adapter backend (voir PLAN_DEPLOIEMENT_MARCHES.md)
# Modifier webapp/backend/main.py pour utiliser modèle custom

# Démarrer serveur
cd webapp/backend
python main.py

# Ouvrir dans navigateur
# http://localhost:8001
```

---

## 📚 Documentation Complète

### 🏪 Cas d'Usage et Contexte

➡️ [CAS_USAGE_MARCHES_CI.md](webapp/CAS_USAGE_MARCHES_CI.md)

- Problématique ivoirienne
- 7 classes détectées
- Impact social et économique
- Architecture technique

### 🏷️ Annotation du Dataset

➡️ [GUIDE_ANNOTATION_IMAGES.md](GUIDE_ANNOTATION_IMAGES.md)

- Collecte de photos
- Utilization de LabelImg
- Format YOLO
- Bonnes pratiques
- Scripts de vérification

### 🚀 Entraînement du Modèle

➡️ [GUIDE_ENTRAINEMENT.md](GUIDE_ENTRAINEMENT.md)

- Configuration environment
- Commandes d'entraînement
- Interprétation des résultats
- Optimization et debugging
- Déploiement

### 📋 Plan de Déploiement

➡️ [PLAN_DEPLOIEMENT_MARCHES.md](webapp/PLAN_DEPLOIEMENT_MARCHES.md)

- Roadmap 6 mois
- Budget détaillé (3 370€/marché)
- KPIs de succès
- Partenaires et financeurs
- Go-to-market

---

## 🎯 Classes Détectées (7)

| #   | Classe           | Description                | Priorité |
| --- | ---------------- | -------------------------- | -------- |
| 0   | **personne**     | Piéton, client, commerçant | ⭐⭐⭐   |
| 1   | **vehicle**     | Moto, taxi, camion         | ⭐⭐⭐   |
| 2   | **etal**         | Stand de marché            | ⭐⭐     |
| 3   | **chariot**      | Brouette, chariot à bras   | ⭐⭐     |
| 4   | **obstacle**     | Marchandises, colis        | ⭐       |
| 5   | **voie_bloquee** | Passage obstrué            | ⭐⭐⭐   |
| 6   | **zone_dense**   | Concentration >10 pers/m²  | ⭐⭐⭐   |

---

## 📊 Résultats Attendus

### Métriques IA

- **Précision (mAP@0.5)** : 65-75%
- **Vitesse** : 10-15 FPS (CPU), 30-50 FPS (GPU)
- **Latence** : <2 secondes
- **Disponibilité** : >99%

### Impact Social

- **Réduction accidents** : -50%
- **Temps d'intervention** : -60%
- **Satisfaction usagers** : +30%
- **ROI** : <12 mois

---

## 💰 Budget Pilote (1 Marché)

| Poste                   | Coût       |
| ----------------------- | ---------- |
| 4 Caméras IP PoE        | 600€       |
| Serveur PC              | 600€       |
| Réseau (switch, câbles) | 150€       |
| Installation            | 300€       |
| Développement logiciel  | 1000€      |
| Formation               | 200€       |
| **TOTAL**               | **3 370€** |

---

## 🗓️ Roadmap

### Phase 1 : Dataset (Semaine 1-2)

- Collecte 1000+ images
- Annotation complète
- Validation qualité

### Phase 2 : Entraînement (Semaine 3)

- Entraînement modèle
- Optimization (mAP > 65%)
- Tests validation

### Phase 3 : Intégration (Semaine 4)

- Adaptation backend/frontend
- Dashboard spécialisé
- Tests intégration

### Phase 4 : Pilote (Semaine 5-8)

- Installation matériel
- Test marché d'Adjamé
- Collecte feedback
- Rapport d'impact

### Phase 5 : Scale (Mois 3-6)

- Extension 3-5 marchés
- Dashboard centralisé
- Formation personnel
- Partenariats

---

## 🤝 Partenaires Potentials

### Institutions

- Mairies (Plateau, Adjamé, Treichville)
- District d'Abidjan
- Ministère du Commerce
- Ministère de la Sécurité

### Entreprises

- Orange CI / MTN CI (connectivité)
- Startups Tech CI (Ecosystem, Ingenosya)
- Banques (financement)

### Académique

- ESATIC (R&D)
- INP-HB (technique)
- Université Félix (études d'impact)

---

## 📞 Contact et Support

**Project** : ZKA Marchés CI  
**Institution** : ESATIC (École Supérieure Africaine des TIC)  
**Année** : 2025  
**Lieu** : Abidjan, Côte d'Ivoire 🇨🇮

**Email** : votre.email@esatic.edu.ci  
**GitHub** : [Votre repo GitHub]  
**LinkedIn** : [Votre profil]

---

## 📄 License

Ce project est développé dans le cadre d'un project académique à l'ESATIC.

La license sera définie en function des partenariats et du modèle économique retenu :

- Open Source (MIT/Apache) pour favoriser adoption
- License commerciale pour marchés spécifiques
- Modèle hybride (core open source, features premium)

---

## 🙏 Remerciements

- **Ultralytics** pour YOLOv5
- **ESATIC** pour l'encadrement
- **Communauté marchés d'Abidjan** pour l'inspiration
- **Tous les contributeurs** au project

---

## 🚀 Contribuer

Ce project vice à avoir un **impact social positif** en Côte d'Ivoire. Les contributions sont bienvenues !

**Comment contribuer** :

1. Collecter/annoter des images de marchés
2. Améliorer le code (backend/frontend)
3. Tester et remonter bugs
4. Proposer nouvelles fonctionnalités
5. Partager l'idée autour de vous

**Domaines d'aide** :

- 📸 Photographie/vidéographie
- 🏷️ Annotation de données
- 💻 Développement web/IA
- 📊 Data science / visualization
- 💼 Business development
- 📢 Communication / marketing

---

## ⭐ Prochaines Étapes (Pour Vous)

1. **Lire la documentation** : [CAS_USAGE_MARCHES_CI.md](webapp/CAS_USAGE_MARCHES_CI.md)
2. **Collecter des images** : Visiter marchés avec smartphone
3. **Annoter le dataset** : Suivre [GUIDE_ANNOTATION_IMAGES.md](GUIDE_ANNOTATION_IMAGES.md)
4. **Entraîner le modèle** : Suivre [GUIDE_ENTRAINEMENT.md](GUIDE_ENTRAINEMENT.md)
5. **Déployer l'application** : Tester en local, puis sur site pilote
6. **Mesurer l'impact** : Collecter données, rédiger rapport
7. **Partager les résultats** : Publication, conférence, démonstration

---

## 💡 Vision Long Terme

**An 1** : 15 marchés Abidjan  
**An 2** : 50+ marchés Côte d'Ivoire  
**An 3** : Afrique de l'Ouest (Dakar, Bamako, Lomé)  
**An 5** : 1000+ sites, 10M+ personnes impactées

**Mission** : Rendre les marchés africans plus **sûrs, efficaces et data-driven** grâce à l'IA.

---

<div align="center">

### 🏪 Le futur des marchés africans commence ici 🇨🇮

**ZKA Marchés CI - Sécurité · Efficacité · Innovation**

Made with ❤️ at ESATIC, Abidjan

</div>

---

**Dernière mise à jour** : 19 décembre 2025  
**Version** : 1.0.0  
**Statut** : 🚧 En développement actif
