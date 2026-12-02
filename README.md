# ZY3D — Site vitrine d'impression 3D

Site one-page moderne, animé et responsive pour **ZY3D**, atelier d'impression 3D.

## Fonctionnalités
- Préchargeur « impression couche par couche » du logo
- Hero avec visuel 3D, ligne laser animée, parallaxe souris/scroll, titres animés (GSAP + SplitType)
- Défilement fluide (Lenis), barre de progression, navbar compacte, curseur personnalisé et boutons magnétiques (desktop)
- Services avec imprimante 3D animée (SVG) qui imprime un objet différent par service
- Processus en 4 étapes, catalogue « Ce que nous imprimons » géré depuis l'admin
- FAQ en accordéon, formulaire de demande enregistré dans Supabase (téléphone, service ou pièce et description obligatoires)
- 100 % responsive : menu plein écran, CTA fixe sur mobile, respect de `prefers-reduced-motion`

## Espace admin — `/admin`
Accessible en ajoutant `/admin` à l'adresse du site (ex. `https://…/ZY3D/admin`).
- **Tableau de bord** : revenus du mois (avec évolution), demandes, clients, graphique 30 jours, statuts, dernières demandes, pièces les plus demandées.
- **Commandes** : toutes les demandes du formulaire, page détail (statut, prix convenu, date de livraison, note interne, appel / WhatsApp / e-mail).
- **Calendrier** : livraisons par jour, alertes « à livrer dans les 48 h ».
- **Clients** et **Notifications** : alerte en temps réel avec son et notification du navigateur à chaque nouvelle demande.
- **Réalisations** : les images et descriptions de la section « Nos réalisations ».
- **Éditeur d'image** (comme les stories WhatsApp) à chaque envoi : recadrage au bon format, zoom, rotation, miroir, luminosité / contraste / saturation, filtres, texte. Il affiche la taille de l'image, la zone gardée, la taille d'enregistrement et la taille d'affichage sur le site.
- **Produits** et **Collections** : le catalogue « Ce que nous imprimons » (la section n'apparaît que s'il y a au moins un produit).
- **Services** : la liste affichée sur le site et proposée dans le formulaire ; une image de service remplace l'animation de l'imprimante.
- **Images** : remplacer l'image d'accueil (hero).

Les données sont dans Supabase (tables `zy3d_*`, voir `supabase/README.md`).

## Personnalisation
Tout se règle en haut du `<script>` de `index.html` :
- `CONFIG` : e-mail, numéro WhatsApp, message WhatsApp pré-rempli et lien Instagram (vide = masqué)


## Lancer en local
Ouvrir `index.html` dans un navigateur, ou :
```bash
python3 -m http.server 8000
```

## Mise en ligne (GitHub Pages)
Settings → Pages → Branch `main` / root → Save.
