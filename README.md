# ZY3D — Site vitrine d'impression 3D

Site one-page moderne, animé et responsive pour **ZY3D**, atelier d'impression 3D.

## Fonctionnalités
- Préchargeur « impression couche par couche » du logo
- Hero avec visuel 3D, ligne laser animée, parallaxe souris/scroll, titres animés (GSAP + SplitType)
- Défilement fluide (Lenis), barre de progression, navbar compacte, curseur personnalisé et boutons magnétiques (desktop)
- Services avec imprimante 3D animée (SVG) qui imprime un objet différent par service
- Processus en 4 étapes, matériaux comparés (cartes 3D tilt), réalisations en bento
- **Estimateur de prix interactif** (matériau, taille, remplissage, finition, quantité, délai) qui pré-remplit le formulaire
- FAQ en accordéon, formulaire de contact (formsubmit.co) avec repli vers l'e-mail
- 100 % responsive : menu plein écran, CTA fixe sur mobile, respect de `prefers-reduced-motion`

## Personnalisation
Tout se règle en haut du `<script>` de `index.html` :
- `CONFIG` : e-mail de réception des demandes, téléphone / WhatsApp
- `PRICING` : grille tarifaire de l'estimateur (frais fixes, prix au gramme, coût horaire, finitions, express)

> Au premier envoi du formulaire, formsubmit.co envoie un e-mail d'activation à l'adresse `CONFIG.email` : cliquez sur le lien pour activer la réception.

## Lancer en local
Ouvrir `index.html` dans un navigateur, ou :
```bash
python3 -m http.server 8000
```

## Mise en ligne (GitHub Pages)
Settings → Pages → Branch `main` / root → Save.
