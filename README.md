# 🌤️ meteo

Petit script **Bash** pour afficher la météo actuelle dans **Polybar**, à partir de l’API [Open-Meteo](https://open-meteo.com).

---

## Utilisation

```
meteo <latitude> <longitude> [--desc]
```

## Exemple

```sh
$ meteo 48.85 2.35
SoNu 21.4C
```

### Avec description

```sh
$ meteo 48.85 2.35 --desc
SoNu 21.4C
Partiellement nuageux.
```

## Codes abrégés

| Code    | Signification   |
| ------- | --------------- |
| So      | Soleil (jour)   |
| Lu      | Lune (nuit)     |
| Nu      | Nuages          |
| Pl      | Pluie           |
| Av      | Averse          |
| Or      | Orage           |
| Gr      | Grêle           |
| Ne      | Neige           |
| Ai      | Neige en grains |
| Br      | Brouillard      |
| Ge      | Gel             |
| Ve      | Vent fort       |

### Exemples

*  So   → Ensoleillé
*  SoNu → Nuageux (partiellement ou modérément)
*  Nu   → Couvert
*  PlVe → Pluie avec vent fort
*  BrGe → Brouillard givrant
*  PlGe → Pluie verglaçante
*  AvNe → Averse de neige

## Dépendances

*  bash
*  curl
*  jq
*  connexion internet

## Exemple d'intégration dans Polybar

```ini
[module/meteo]
type = custom/script
exec = meteo 48.85 2.35
interval = 900
```

