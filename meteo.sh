#! /usr/bin/env bash

__help() {
cat << EOB >&2
meteo - La météo, tout simplement.

UTILISATION :
meteo <latitude> <longitude> [--desc]

AFFICHAGE :
  La météo est affichée sous la forme suivante : SoNu 22.3C

  La partie droite correspond à la température et la partie gauche
  représente le temps qu'il fait sous la forme d'une concaténation
  de chaînes de deux caractères dont la signification est la suivante :

  | Code    | Signification   |
  | ------- | --------------- |
  | So      | Soleil (jour)   |
  | Lu      | Lune (nuit)     |
  | Nu      | Nuages          |
  | Ui      | Bruine          |
  | Pl      | Pluie           |
  | Av      | Averse          |
  | Or      | Orage           |
  | Gr      | Grêle           |
  | Ne      | Neige           |
  | Ai      | Neige en grains |
  | Br      | Brouillard      |
  | Ge      | Gel             |
  | Ve      | Vent fort       |

  --desc
    Affiche la description textuelle du temps qu'il fait actuellement
    dans la ville située aux coordonnées fournies en paramètre.

EOB
}

__err() {
  echo "-- --.-C"
  >&2 echo -e "\033[31mErreur\033[0m : ${@,,}"
  exit 1
}

check_coord() {
  [[ $2 =~ ^-?([0-9]+)(\.[0-9]+)?$ ]] && {
    [[ $1 == "-a" ]] && {
      (( ${BASH_REMATCH[1]} > 90 )) && return 1
      return 0
    }

    [[ $1 == "-o" ]] && {
      (( ${BASH_REMATCH[1]} > 180 )) && return 1
      return 0
    }
  }

  return 1
}

get_field() {
  echo "$JSONRESPONSE" | jq -r ".$1" 2> /dev/null ||
    echo "{ "error": { "reason": "mais que se passe-t-il ?" } }"
}

[[ $1 ]] || { __help; exit 1; }
[[ $2 ]] || { __help; exit 1; }

URL="https://api.open-meteo.com/v1/forecast?latitude=LAT&longitude=LON&current=temperature_2m,apparent_temperature,weather_code,wind_speed_10m,is_day&timezone=auto&forecast_days=1&timeformat=unixtime"

LATITUDE="$1";  shift
LONGITUDE="$1"; shift

check_coord -a "$LATITUDE"  || __err "latitude invalide"
check_coord -o "$LONGITUDE" || __err "longitude invalide"

NIGHTDAY=("Lu" "So")

URL="${URL/LAT/"$LATITUDE"}"
URL="${URL/LON/"$LONGITUDE"}"

JSONRESPONSE="$(curl --silent "$URL")"

error="$(get_field error)"

[[ $error != null ]] && {
  reason="$(get_field reason)"
  __err "$reason"
}

is_day="$(get_field current.is_day)"
is_day="${is_day%.*}" # NOTE:(teegre) 2026-02-26 `is_day` is now a float...
weather_code="$(get_field current.weather_code)"
temperature="$(get_field current.temperature_2m)"
apparent="$(get_field current.apparent_temperature)"
wind_speed="$(get_field current.wind_speed_10m)"
day_night="${NIGHTDAY[$is_day]}"

weather=
# source: <https://open-meteo.com/en/docs>
# 0	          Clear sky
# 1, 2, 3	    Mainly clear, partly cloudy, and overcast
# 45, 48	    Fog and depositing rime fog
# 51, 53, 55  Drizzle: Light, moderate, and dense intensity
# 56, 57	    Freezing Drizzle: Light and dense intensity
# 61, 63, 65	Rain: Slight, moderate and heavy intensity
# 66, 67	    Freezing Rain: Light and heavy intensity
# 71, 73, 75	Snow fall: Slight, moderate, and heavy intensity
# 77	        Snow grains
# 80, 81, 82	Rain showers: Slight, moderate, and violent
# 85, 86	    Snow showers slight and heavy
# 95        	Thunderstorm: Slight or moderate
# 96, 99      Thunderstorm with slight and heavy hail

case "$weather_code" in
  0)        weather+="$day_night"     ;;
  1|2)      weather+="${day_night}Nu" ;;
  3)        weather+="Nu"             ;;
  45)       weather+="Br"             ;;
  48)       weather+="BrGe"           ;;
  51|53|55) weather+="Ui"             ;;
  56|57)    weather+="UiGe"           ;;
  61|63|65) weather+="Pl"             ;;
  66|67)    weather+="PlGe"           ;;
  71|73|75) weather+="Ne"             ;;
  77)       weather+="Ai"             ;;
  80|81|82) weather+="Av"             ;;
  85|86)    weather+="AvNe"           ;;
  95)       weather+="Or"             ;;
  96|99)    weather+="Gr"             ;;
esac

((${wind_speed%%.*} >= 25)) && wind=1
[[ $wind ]] && weather+="Ve"

echo "$weather ${apparent}C"

[[ $1 == --desc ]] && {
  case "$weather_code" in
    0)
        ((is_day == 1)) && : "Ensoleillé."
        ((is_day == 0)) && : "Ciel dégagé."
        ;;
    1)  : "Partiellement dégagé."                  ;;
    2)  : "Partiellement nuageux."                 ;;
    3)  : "Temps couvert."                         ;;
    45) : "Brouillard."                            ;;
    48) : "Brouillard givrant."                    ;;
    51) : "Bruine."                                ;;
    53) : "Bruine modérée."                        ;;
    55) : "Forte bruine."                          ;;
    56) : "Bruine givrante."                       ;;
    57) : "Forte bruine givrante."                 ;;
    61) : "Pluie."                                 ;;
    63) : "Pluie modérée."                         ;;
    65) : "Forte pluie."                           ;;
    66) : "Pluie verglaçante."                     ;;
    67) : "Forte pluie verglaçante."               ;;
    71) : "Chutes de neige."                       ;;
    73) : "Chutes de neige modérées."              ;;
    75) : "Fortes chutes de neige."                ;;
    80) : "Averse."                                ;;
    81) : "Averse modérée."                        ;;
    82) : "Forte averse."                          ;;
    85) : "Averse de neige."                       ;;
    86) : "Forte averse de neige."                 ;;
    95) : "Orage."                                 ;;
    96) : "Orage de grêle modéré."                 ;;
    99) : "Violent orage de grêle."                ;;
  esac
  desc="$_"
    desc+="\nTempérature à 2m : ${temperature}C"
  [[ $wind ]] && desc+="\nVent : ${wind_speed} km/h"
  echo -e $desc
}
