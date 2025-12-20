@echo off
chcp 65001 > nul
echo.
echo ========================================
echo   🚀 ZKA Marchés CI - Menu Principal
echo ========================================
echo.
echo Que voulez-vous faire ?
echo.
echo 1. 📦 Initialiser le dataset (première fois)
echo 2. 🔍 Vérifier le dataset
echo 3. 🖼️  Visualiser les annotations
echo 4. 🔀 Répartir en train/val/test
echo 5. 🏋️  Entraîner le modèle
echo 6. 🧪 Tester le modèle
echo 7. 🌐 Lancer l'application web
echo 8. 📚 Ouvrir la documentation
echo 9. ❌ Quitter
echo.
set /p choice="Votre choix (1-9): "

if "%choice%"=="1" goto init
if "%choice%"=="2" goto check
if "%choice%"=="3" goto visualize
if "%choice%"=="4" goto split
if "%choice%"=="5" goto train
if "%choice%"=="6" goto test
if "%choice%"=="7" goto webapp
if "%choice%"=="8" goto docs
if "%choice%"=="9" goto end

echo Choix invalide!
pause
goto menu

:init
echo.
echo 📦 Initialisation du dataset...
python scripts\setup_dataset.py
echo.
echo ✅ Dataset initialisé!
echo.
echo 📝 PROCHAINES ÉTAPES:
echo    1. Collecter des photos des marchés d'Abidjan
echo    2. Les placer dans: dataset_marches_ci\images\
echo    3. Annoter avec LabelImg: pip install labelImg
echo    4. Revenir au menu pour répartir le dataset
echo.
pause
goto menu

:check
echo.
echo 🔍 Vérification du dataset...
python scripts\check_dataset.py
echo.
pause
goto menu

:visualize
echo.
echo 🖼️  Visualisation des annotations
echo.
echo Quel split ?
echo 1. Train
echo 2. Val
echo 3. Test
set /p split_choice="Votre choix (1-3): "

if "%split_choice%"=="1" set split=train
if "%split_choice%"=="2" set split=val
if "%split_choice%"=="3" set split=test

python scripts\visualize_annotations.py --split %split%
goto menu

:split
echo.
echo 🔀 Répartition en train/val/test...
echo.
set /p confirm="Cela va réorganiser vos images. Continuer ? (o/n): "
if /i not "%confirm%"=="o" goto menu

python scripts\split_dataset.py
echo.
echo ✅ Dataset réparti!
pause
goto menu

:train
echo.
echo 🏋️  Entraînement du modèle YOLOv5
echo.
echo Quel matériel utilisez-vous ?
echo 1. CPU (lent, 6-12h)
echo 2. GPU (rapide, 1-3h)
echo 3. Google Colab (voir documentation)
set /p hardware="Votre choix (1-3): "

if "%hardware%"=="3" (
    echo.
    echo 📚 Ouvrez GUIDE_ENTRAINEMENT.md section "Google Colab"
    start GUIDE_ENTRAINEMENT.md
    pause
    goto menu
)

echo.
set /p epochs="Nombre d'epochs (défaut: 100): "
if "%epochs%"=="" set epochs=100

if "%hardware%"=="1" (
    echo.
    echo ⏰ Entraînement CPU - Durée estimée: 6-12 heures
    python train.py --img 640 --batch 8 --epochs %epochs% --data data/marches_ci.yaml --weights yolov5s.pt --name marches_ci_v1 --patience 10
) else (
    echo.
    echo ⚡ Entraînement GPU - Durée estimée: 1-3 heures
    python train.py --img 640 --batch 16 --epochs %epochs% --data data/marches_ci.yaml --weights yolov5s.pt --name marches_ci_v1 --device 0 --patience 10
)

echo.
echo ✅ Entraînement terminé!
echo 📊 Résultats dans: runs\train\marches_ci_v1\
echo.
pause
goto menu

:test
echo.
echo 🧪 Test du modèle
echo.
echo Sur quoi tester ?
echo 1. Images de test
echo 2. Webcam
echo 3. Vidéo
set /p source_choice="Votre choix (1-3): "

set source=dataset_marches_ci/test/images/
if "%source_choice%"=="2" set source=0
if "%source_choice%"=="3" (
    set /p video_path="Chemin de la vidéo: "
    set source=%video_path%
)

echo.
echo 🚀 Lancement détection...
python detect.py --weights runs/train/marches_ci_v1/weights/best.pt --source %source% --conf 0.35

echo.
echo ✅ Résultats dans: runs\detect\exp\
pause
goto menu

:webapp
echo.
echo 🌐 Lancement de l'application web ZKA...
echo.
cd webapp
call start.ps1
cd ..
pause
goto menu

:docs
echo.
echo 📚 Ouverture de la documentation...
echo.
echo 1. Guide de Démarrage Rapide
echo 2. Guide d'Annotation
echo 3. Guide d'Entraînement
echo 4. Cas d'Usage Marchés CI
echo 5. Plan de Déploiement
echo 6. README Complet
set /p doc_choice="Quel document (1-6): "

if "%doc_choice%"=="1" start DEMARRAGE_RAPIDE.md
if "%doc_choice%"=="2" start GUIDE_ANNOTATION_IMAGES.md
if "%doc_choice%"=="3" start GUIDE_ENTRAINEMENT.md
if "%doc_choice%"=="4" start webapp\CAS_USAGE_MARCHES_CI.md
if "%doc_choice%"=="5" start webapp\PLAN_DEPLOIEMENT_MARCHES.md
if "%doc_choice%"=="6" start README_ZKA_MARCHES.md

pause
goto menu

:end
echo.
echo 👋 Au revoir!
exit

:menu
cls
goto :eof
