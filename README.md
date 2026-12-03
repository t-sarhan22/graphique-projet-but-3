# Tableau de bord interactif – Fréquentation des musées

## 1. Présentation du projet

Ce projet répond à la question :

**Comment la fréquentation des musées a-t-elle évolué et quelles différences observe-t-on entre les établissements ?**

L'application est développée en **R avec Shiny**. Elle permet d'explorer les données de fréquentation des musées, de comparer les établissements et d'observer la répartition des entrées payantes et gratuites.

La base fournie couvre les années **2014 à 2024**. Elle contient 12 292 lignes et 1 011 noms de musées distincts sur l'ensemble de la période. Le nombre de musées renseignés varie d'une année à l'autre.

## 2. Contenu du dépôt

- `app.R` : code complet de l'application Shiny.
- `ENTREES_ET_CATEGORIES_DE_PUBLIC.csv` : base de données utilisée.
- `README.md` : présentation de la démarche et instructions d'exécution.

## 3. Démarche d'analyse

### Préparation des données

Le fichier CSV est importé avec le séparateur `;`. Les variables nécessaires à l'analyse sont vérifiées, les années et les fréquentations sont converties en types numériques, et les lignes sans nom de musée, année ou total exploitable sont écartées.

Les valeurs manquantes des variables `payant` et `gratuit` ne sont pas remplacées arbitrairement par zéro : les sommes sont calculées en ignorant les valeurs manquantes. Les variables de détail sur les catégories de public ne sont pas utilisées dans les graphiques principaux, car elles comportent une part importante de valeurs manquantes.

### Analyses proposées

1. **Évolution annuelle** : somme des entrées par année.
2. **Entrées payantes et gratuites** : comparaison des deux catégories.
3. **Comparaison régionale** : régions ayant les volumes d'entrées les plus élevés dans la sélection.
4. **Classement des musées** : dix musées les plus fréquentés sur la période filtrée.
5. **Tableau détaillé** : entrées cumulées par musée, ville et région.

Les filtres permettent de sélectionner une période, une ou plusieurs régions, un ou plusieurs musées et, en option, d'exclure les fréquentations nulles.

## 4. Premiers résultats observés dans la base

Sur l'ensemble des lignes de la base, la fréquentation agrégée est d'environ :

- **65,9 millions d'entrées en 2019** ;
- **23,8 millions en 2020**, soit une baisse d'environ **63,9 %** par rapport à 2019 ;
- **62,4 millions en 2022** ;
- **68,9 millions en 2023** ;
- **71,2 millions en 2024**, soit environ **8,0 % de plus qu'en 2019**.

La baisse très marquée en 2020 est compatible avec la période de fermeture et de restrictions liée à la crise sanitaire. La reprise apparaît ensuite dans les données agrégées.

En 2024, les plus fortes fréquentations enregistrées dans la base concernent notamment le musée du Louvre et le musée national des châteaux de Versailles et de Trianon.

**Précaution d'interprétation :** le nombre de musées présents dans la base n'est pas constant selon les années (946 en 2019 contre 858 en 2024). Les évolutions des totaux agrégés doivent donc être interprétées en tenant compte de cette variation de couverture. Une hausse du total ne signifie pas nécessairement que chaque musée a connu une hausse de fréquentation.

## 5. Règles d'intégrité graphique appliquées

Les règles sont inspirées du cours GoldenViz, chapitre « Intégrité » :

1. **Échelle appropriée (règle 17)** : les graphiques en barres commencent à zéro afin de ne pas amplifier artificiellement les différences.
2. **Type de graphique adapté (règle 18)** : une courbe est utilisée pour les séries temporelles et des barres pour les comparaisons entre catégories.
3. **Éviter les doubles axes (règle 20)** : les variables sont présentées sur des graphiques séparés lorsqu'elles n'ont pas la même unité ou la même échelle.
4. **Cohérence des couleurs catégorielles (règle 24)** : les entrées payantes restent bleues et les entrées gratuites orange.
5. **Rapport hauteur/largeur cohérent (règle 22)** : les graphiques ont des dimensions adaptées à la lecture des tendances et des libellés.
6. **Base des aires (règle 21)** : aucun graphique en aires tronqué n'est utilisé.
7. **Référence zéro pour les valeurs divergentes (règle 25)** : si une analyse d'écarts positifs/négatifs est ajoutée, une ligne de référence à zéro devra être affichée. Cette représentation n'est pas nécessaire dans les graphiques actuels, qui présentent des volumes non négatifs.

## 6. Installation et exécution

### Prérequis

- R (version récente recommandée).
- RStudio (recommandé).

### Étapes

1. Télécharger ou cloner le dépôt GitHub.
2. Placer `app.R` et `ENTREES_ET_CATEGORIES_DE_PUBLIC.csv` dans le même dossier.
3. Ouvrir le fichier `app.R` dans RStudio.
4. Exécuter le code avec le bouton **Run App**, ou lancer dans la console :

```r
shiny::runApp()
```

Les packages nécessaires sont vérifiés et installés automatiquement au démarrage si besoin.

## 7. Source du cours

Les règles d'intégrité graphique sont inspirées de :

https://goldenviz.org/fr/integrity.html

## 8. Limites

- Les résultats dépendent du périmètre et de la qualité de la base fournie.
- Le nombre d'établissements renseignés change selon les années.
- Certaines variables de détail du public sont incomplètes.
- Les entrées cumulées ne doivent pas être confondues avec une moyenne par musée ou une évolution à périmètre constant.
