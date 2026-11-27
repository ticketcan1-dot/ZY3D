# Base de données ZY3D (Supabase partagé)

Installation : exécutez `zy3d_schema.sql` dans **Supabase → SQL Editor** (ré-exécutable sans risque), puis renseignez l'URL et la clé publique du projet dans `assets/config.js`.

ZY3D utilise le même projet Supabase que les autres projets, **sans toucher à leurs tables**.
Tout ce qui appartient à ZY3D est préfixé `zy3d_` :

| Objet | Rôle |
|---|---|
| `zy3d_admins` | comptes autorisés à entrer dans `/admin` |
| `zy3d_services` | services affichés sur le site et dans le formulaire |
| `zy3d_collections` | collections du catalogue « Ce que nous imprimons » |
| `zy3d_products` | pièces du catalogue (image, prix, matériau…) |
| `zy3d_showcase` | section « Nos réalisations » (image, titre, description) |
| `zy3d_media` | image d'accueil remplaçable (hero) |
| `zy3d_orders` | demandes envoyées par les visiteurs |
| `zy3d_is_admin()` | fonction utilisée par les règles RLS |
| bucket `zy3d` | stockage des images |

Règles de sécurité (RLS) :
- les visiteurs lisent uniquement les services / collections / produits **actifs** et les images ;
- les visiteurs peuvent **créer** une demande (statut `nouveau`) mais ne peuvent pas lire les demandes ;
- seuls les comptes présents dans `zy3d_admins` peuvent tout lire, modifier et envoyer des images.
  Un administrateur d'un autre projet n'a aucun accès à ZY3D, et inversement.

## Ajouter un autre administrateur
1. Supabase → Authentication → Users → *Add user* (e-mail + mot de passe).
2. SQL Editor :
```sql
insert into public.zy3d_admins (user_id)
select id from auth.users where email = 'nouvel-admin@exemple.com';
```
