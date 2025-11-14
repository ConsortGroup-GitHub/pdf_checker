# PDF Checker

Ce dépôt contient une suite de tests Robot Framework permettant de vérifier la présence de contenus précis dans un ou plusieurs fichiers PDF. Les bibliothèques Python situées dans `resources/` fournissent des mots-clés personnalisés s'appuyant sur **PyPDF2** ou sur **RPA Framework** pour extraire et nettoyer le texte des documents, tandis que les scénarios de test se trouvent dans le dossier `tests/`.

## Prérequis

- Python 3.10 ou supérieur (les tests ont été validés avec Python 3.11)
- `pip` pour installer les dépendances
- Optionnel : `make` si vous souhaitez automatiser certaines commandes (non fourni dans ce dépôt)

## Installation

Il est fortement recommandé d'isoler les dépendances dans un environnement virtuel. Voici un exemple avec le module standard `venv` :

```bash
# 1. Cloner le dépôt
$ git clone <url-du-repo>
$ cd pdf_checker

# 2. Créer un environnement virtuel nommé .venv
$ python -m venv .venv

# 3. Activer l'environnement virtuel
# Sous Linux / macOS
$ source .venv/bin/activate

# Sous Windows PowerShell
$ .venv\\Scripts\\Activate.ps1

# Sous Windows CMD
$ .venv\\Scripts\\activate.bat

# 4. Mettre à jour pip (facultatif mais recommandé)
(.venv) $ python -m pip install --upgrade pip

# 5. Installer les dépendances du projet
(.venv) $ pip install -r requirements.txt
```

Une fois ces étapes terminées, vous disposez d'un environnement prêt à exécuter les tests Robot Framework fournis.

## Structure du projet

- `pdfs/` : exemples de PDF utilisés par les tests.
- `resources/` : bibliothèques Python exposant des mots-clés personnalisés pour Robot Framework.
- `tests/` : suites Robot Framework démontrant différentes stratégies de vérification.
- `requirements.txt` : dépendances Python nécessaires.
- `log.html`, `report.html`, `output.xml` : exemples de rapports générés par Robot Framework.

## Lancer les tests

Après avoir activé votre environnement virtuel et installé les dépendances, exécutez les commandes suivantes :

```bash
# Lancer tous les tests Robot Framework
(.venv) $ robot tests

# Lancer un test spécifique
(.venv) $ robot tests/check_pdf_text.robot
```

Les rapports HTML générés (`log.html` et `report.html`) seront disponibles à la racine du projet. Ils résument les contrôles effectués et mettent en évidence les éventuels échecs.

## Personnaliser les contrôles

1. **Modifier les PDF analysés** : placez vos propres fichiers dans le dossier `pdfs/` et mettez à jour les variables `${PDF_PATH}` dans les fichiers `.robot` pour pointer vers ces documents.
2. **Ajouter des textes à vérifier** : ajustez les listes `@{TEXTS_AND_PAGES}` dans les suites Robot pour définir les chaînes attendues et les numéros de page associés.
3. **Créer de nouveaux mots-clés** : éditez `resources/PDFKeywords.py` (PyPDF2) ou `resources/PDFKeywordsRPA.py` (RPA Framework) pour enrichir la logique métier. Ces fichiers sont importés dans les suites via la section `*** Settings ***`.

## Dépannage

- **Le texte n'est pas trouvé alors qu'il est visible dans le PDF** : pensez à vérifier les caractères spéciaux (apostrophes, ligatures, tirets). Les bibliothèques fournies réalisent déjà un nettoyage, mais vous pouvez l'adapter en modifiant les méthodes `extract_text_from_page`.
- **Erreur de page hors limites** : assurez-vous que le numéro de page indiqué commence à 1 et ne dépasse pas le nombre total de pages du document.
- **Problèmes d'encodage** : si vous travaillez avec des PDF contenant des caractères non latins, étendez les règles de normalisation dans `PDFKeywords.py` ou `PDFKeywordsRPA.py`.

## Aller plus loin

- Intégrez l'exécution de `robot` dans votre pipeline CI/CD afin d'automatiser le contrôle qualité des PDF générés.
- Combinez ces tests avec des scénarios Selenium ou Requests (déjà disponibles dans les dépendances) pour valider l'ensemble d'un processus métier.

## Licence

Aucune licence spécifique n'est fournie avec ce dépôt. Veillez à respecter les licences des dépendances listées dans `requirements.txt` si vous réutilisez ce projet.
