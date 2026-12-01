#!/usr/bin/env bash

# Exit right away if there are any errors
set -e

game_directory="/home/$USER/.steam/steam/steamapps/common/Sid Meier's Civilization VI"
depot_directory="/home/$USER/.local/share/Steam/steamrt64/steamapps/content/app_289070/depot_289071"

if [[ ! -d "${game_directory}" ]]; then
  echo "Error: Civ 6 game directory not found; update game_directory in this file and try again"
  exit 1
fi

if [[ ! -d "${depot_directory}" ]]; then
  echo "Error: Civ 6 Windows depot directory not found; update depot_directory in this file and try again"
  exit 1
fi

if [[ ! -d "${game_directory}/steamassets/dlc/greatnegotiators" ]]; then
  echo "Copying Great Negotiators"
  pushd "${depot_directory}" >/dev/null
  cp -r DLC/GreatNegotiators "${game_directory}/steamassets/dlc/"
  mv "${game_directory}/steamassets/dlc/GreatNegotiators" "${game_directory}/steamassets/dlc/greatnegotiators"
  find "${game_directory}/steamassets/dlc/greatnegotiators" -depth -name '*[A-Z]*'|sed -n 's/\(.*\/\)\(.*\)/mv -n -T "\1\2" "\1\L\2"/p'|sh
  cp Base/Assets/Civ6_bb0f61349c2e040c.xml "${game_directory}/steamassets/base/assets/civ6_bb0f61349c2e040c.xml"
  cp Base/Assets/Text/en_US/GreatNegotiators_PackageText.xml "${game_directory}/steamassets/base/assets/text/en_us/greatnegotiators_packagetext.xml"
  popd > /dev/null
fi

if [[ ! -d "${game_directory}/steamassets/dlc/rulersofthesahara" ]]; then
  echo "Copying Rulers of the Sahara"
  pushd "${depot_directory}" >/dev/null
  cp -r DLC/RulersOfTheSahara "${game_directory}/steamassets/dlc/"
  mv "${game_directory}/steamassets/dlc/RulersOfTheSahara" "${game_directory}/steamassets/dlc/rulersofthesahara"
  cp Base/Assets/Civ6_bc83daa5228c0a97.xml "${game_directory}/steamassets/base/assets/civ6_bc83daa5228c0a97.xml"
  cp Base/Assets/Text/en_US/RulersOfTheSahara_PackageText.xml "${game_directory}/steamassets/base/assets/text/en_us/rulersofthesahara_packagetext.xml"
  popd > /dev/null

  find "${depot_directory}/DLC/RulersOfTheSahara" -iname '*.blp' \
    -exec sh -c '
      relative=${1#"$2"/}
      ./scripts/re-sign-blp.sh "$1" "$3/$relative"
    ' sh {} "${depot_directory}/DLC/RulersOfTheSahara" \
      "${game_directory}/steamassets/dlc/rulersofthesahara" \;

  find "${game_directory}/steamassets/dlc/rulersofthesahara" -depth -name '*[A-Z]*'|sed -n 's/\(.*\/\)\(.*\)/mv -n -T "\1\2" "\1\L\2"/p'|sh
fi

# TODO: add other DLC
