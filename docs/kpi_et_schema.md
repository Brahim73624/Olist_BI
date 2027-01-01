# Proposition KPI et modèle dimensionnel

## Problématique et public

Comment la place de marché peut-elle augmenter ses ventes tout en améliorant la fiabilité des livraisons et l'expérience client ? Le tableau de bord s'adresse à la direction e-commerce, aux responsables logistiques et aux responsables de catégorie. Les analyses portent sur la période observée 2016–2018.

## KPI

| KPI | Définition et formule | Dimensions d'analyse | Intérêt métier |
|---|---|---|---|
| Chiffre d'affaires produits (BRL) | Somme de `price` dans `fact_detail_commande` | Date d'achat, catégorie, produit, vendeur, état client | Mesurer les ventes hors fret |
| Frais de port (BRL) | Somme de `freight_value` dans `fact_detail_commande` | Date, catégorie, vendeur, état client | Suivre le coût de livraison facturé |
| Panier moyen produits (BRL/commande) | Somme `price` / nombre distinct de commandes dans `fact_detail_commande` | Date, catégorie, vendeur, état client | Comparer la valeur des commandes |
| Commandes livrées | Nombre de lignes dans `fact_livraison` | Date, état client, statut | Suivre le volume réellement abouti |
| Délai moyen de livraison (jours) | Moyenne de `delivery_days` pour les commandes livrées | Date, état client, vendeur (via pont commande-vendeur si nécessaire) | Mesurer la rapidité logistique |
| Taux de retard (%) | 100 × commandes livrées avec `is_late = true` / commandes livrées avec un statut de retard connu | Date, état client, vendeur via pont | Évaluer le respect de la promesse client |
| Retard moyen (jours) | Moyenne de `delay_days` positive, uniquement pour commandes en retard | Date, état client | Quantifier l'ampleur des retards |
| Note moyenne (/5) | Moyenne de `review_score` non nul dans `fact_satisfaction` | Date de l'avis, état client | Suivre la satisfaction déclarée |
| Taux de mauvaises notes (%) | 100 × avis de note ≤ 2 / avis avec une note | Date d'achat, état client, statut de retard | Détecter les expériences très insatisfaisantes |
| Part de commandes multi-échéances (%) | 100 × commandes dont `max_payment_installments > 1` / commandes avec données de paiement | Date, catégorie via les articles, état client | Étudier le recours au paiement fractionné |

Les exports KPI déjà présents dans `data_BI` restent des sorties du notebook de préparation. Les mesures par vendeur sont calculées à partir de `fact_detail_commande`, avec une déduplication du couple commande-vendeur. Comme une commande peut contenir plusieurs vendeurs, ne pas additionner les comptes par vendeur pour obtenir le total global.

## Schéma en étoile proposé

### `fact_detail_commande` — ventes

- **Grain :** une ligne par article (`order_id`, `order_item_id`).
- **Mesures additives :** prix produit (`item_price`), fret (`freight_value`), total ligne (`item_total`).
- **Clés :** commande, numéro de ligne et vendeur.
- **Dimensions :** `dim_order`, `dim_seller`.
- Somme des prix produits = chiffre d'affaires hors fret. Cette table ne contient pas de paiement/avis répliqué.

### `fact_livraison` et `fact_satisfaction` — livraison et satisfaction

- **Grain :** une ligne par commande (`order_id`).
- **Mesures/attributs :** statut, délai, jours de retard, indicateur livré/en retard, paiement total, échéances, avis et note.
- **Clés :** commande, client et date d'achat. Une future table de pont `bridge_order_seller` permettra l'analyse vendeur sans fausse relation directe entre fait commande et dimension vendeur.
- Ne pas sommer `payment_total` après jointure directe aux lignes d'articles.

### Dimensions et hiérarchies

- `dim_date` : date → mois → trimestre → année.
- `dim_customer` : client → ville → état. Les champs sont ceux du dataset anonymisé; aucune tentative de réidentification.
- `dim_seller` : vendeur → ville → état.
- La géolocalisation Olist a plusieurs points par préfixe postal; aucun point n'est arbitrairement agrégé ici. La dimension géographique par région reste à construire si une règle de déduplication justifiée est retenue.

## Nettoyage et provenance

Les sources sont les CSV Olist distribués dans `data_BI`; aucune donnée externe n'est actuellement intégrée. Les staging typent les dates et nombres, normalisent les états/statuts et dédoublonnent les entités sur leurs clés. Les avis sont ramenés au dernier avis daté par commande. Les paiements sont sommés par commande avant jointure. Les catégories absentes deviennent « inconnue » et les traductions indisponibles « unknown ». Les dates manquantes sont conservées et les KPI de livraison sont nuls quand leur calcul est impossible. La page Kaggle du [jeu Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) affiche la licence **CC BY-NC-SA 4.0** (consultée le 2 décembre 2026); citer la source et respecter cette licence dans le rendu final.
