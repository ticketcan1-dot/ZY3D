# ZY3D — Site vitrine d'impression 3D

Site one-page moderne, animé et responsive pour **ZY3D**, atelier d'impression 3D.

## Fonctionnalités
- Préchargeur « impression couche par couche » du logo
- Hero avec visuel 3D, ligne laser animée, parallaxe souris/scroll, titres animés (GSAP + SplitType)
- Défilement fluide (Lenis), barre de progression, navbar compacte, curseur personnalisé et boutons magnétiques (desktop)
- Services avec imprimante 3D animée (SVG) qui imprime un objet différent par service
- Processus en 4 étapes, matériaux comparés (cartes 3D tilt), réalisations en bento
- **Estimateur de prix interactif** (matériau, taille, remplissage, finition, quantité, délai) qui pré-remplit le formulaire
- FAQ en accordéon, formulaire de demande enregistré dans Supabase (téléphone, service ou pièce et description obligatoires)
- 100 % responsive : menu plein écran, CTA fixe sur mobile, respect de `prefers-reduced-motion`

## Espace admin — `/admin`
Accessible en ajoutant `/admin` à l'adresse du site (ex. `https://…/ZY3D/admin`).
- **Tableau de bord** : revenus du mois (avec évolution), demandes, clients, graphique 30 jours, statuts, dernières demandes, pièces les plus demandées.
- **Commandes** : toutes les demandes du formulaire, page détail (statut, prix convenu, date de livraison, note interne, appel / WhatsApp / e-mail).
- **Calendrier** : livraisons par jour, alertes « à livrer dans les 48 h ».
- **Clients** et **Notifications** : alerte en temps réel avec son et notification du navigateur à chaque nouvelle demande.
- **Produits** et **Collections** : le catalogue « Ce que nous imprimons » (la section n'apparaît que s'il y a au moins un produit).
- **Services** : la liste affichée sur le site et proposée dans le formulaire ; une image de service remplace l'animation de l'imprimante.
- **Images** : remplacer le visuel du hero, de l'estimateur et des matériaux.

Les données sont dans Supabase (tables `zy3d_*`, voir `supabase/README.md`).

## Personnalisation
Tout se règle en haut du `<script>` de `index.html` :
- `CONFIG` : e-mail et téléphone / WhatsApp affichés sur le site
- `PRICING` : grille tarifaire de l'estimateur (frais fixes, prix au gramme, coût horaire, finitions, express)


## Lancer en local
Ouvrir `index.html` dans un navigateur, ou :
```bash
python3 -m http.server 8000
```

## Mise en ligne (GitHub Pages)
Settings → Pages → Branch `main` / root → Save.
