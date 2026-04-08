# Projet Informatique Scientifique

## Description
Ce projet est divisé en deux parties :
- PIS : implémentation d’algorithmes de recherche de chemin
- PISV2 : extension avec gestion de robots

---

## Première partie : PIS.jl

Cette partie permet d’exécuter différents algorithmes de recherche sur des cartes.

### Utilisation

Appel des fonctions : Fonction("nom.map", Cord(x1, y1), Cord(x2, y2)) , avec (x1,y1) les coordonnées du départ et (x2,y2) les coordonnées de l'arrivée, Fonction = BFS - Dijkstra - Astar - Glouton

exemple : BFS("test/theglaive.map",Cord(300,400),Cord(1,589))


---

## Seconde partie : PISV2.jl

Cette partie ajoute la gestion de robots.

### Utilisation

1. Ajouter les robots dans la fonction `main`  
2. Lancer le programme dans le REPL Julia avec la fonction main()

### Tests
- Des exemples de tests sont disponibles dans le dossier `res/`  
- Il est possible de tester ces instances (elles sont présentes en commentaire dans la fonction `main`)  


---

## Organisation du projet

- `src/` : code source  
- `map/` : fichiers de cartes  
- `test/` : cartes de test (vu en cours)  
- `res/` : résultats et exemples d’exécution  
- `pseudocode+reflexion/` : brouillons pour les deux parties du projet (choix d'implémentation + pseudocode)

