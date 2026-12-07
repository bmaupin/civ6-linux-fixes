#!/usr/bin/env bash

game_directory="/home/$USER/.steam/steam/steamapps/common/Sid Meier's Civilization VI"
depot1_directory="/home/$USER/.local/share/Steam/steamrt64/steamapps/content/app_289070/depot_289071"
depot2_directory="/home/$USER/.local/share/Steam/steamrt64/steamapps/content/app_289070/depot_289072"

if [[ ! -d "${game_directory}" ]]; then
  echo "Error: Civ 6 game directory not found; update game_directory in this file and try again" >&2
  exit 1
fi

lua_patch () {
  bin_path="${1}"

  # Get the virtual address we need to patch
  virtual_addresses=$(objdump --demangle --disassemble "${bin_path}" | grep -A20 -B5 'LuaSystem::LuaScriptSystem::LuaScriptSystem' | grep 'movabs $0xffffffff00000000' | awk '{print $1}' | cut -d : -f 1)

  if [[ -z "$virtual_addresses" ]]; then
    if objdump --demangle --disassemble "${bin_path}" | grep -A20 -B5 'LuaSystem::LuaScriptSystem::LuaScriptSystem' | grep -q 'movabs $0xffffffff00000001'; then
      echo "Lua patch already applied"
      return
    else
      echo "Unable to find addresses to patch; has the file already been patched?"
      exit 1
    fi
  else
    echo "Applying Lua patch"
  fi

  # Get the file offset corresponding to the virtual address of the search string
  text_file_offset=$(objdump -h "${bin_path}" | grep .text | awk '{ print $6 }')
  text_virtual_offset=$(objdump -h "${bin_path}" | grep .text | awk '{ print $4 }')

  # Patch each virtual address found
  for virtual_address in ${virtual_addresses}; do
      file_offset=$((0x$virtual_address + 0x$text_file_offset - 0x$text_virtual_offset))

      bytes=$(xxd -p -l 10 --seek "${file_offset}" "${bin_path}" | tr -d '\n')

      # Make sure bytes match what we expect
      if [[ "${bytes}" != "48b800000000ffffffff" ]]; then
          echo "Unexpected bytes at offset ${file_offset}: ${bytes}"
          echo "This shouldn't happen; please check the binary file."
          exit 1
      fi

      patched_bytes='48b801000000ffffffff'

      echo "Patching bytes at offset ${file_offset} from ${bytes} to ${patched_bytes}"

      # Write the patched bytes back to the binary file
      echo "${patched_bytes}" | xxd -p -r | dd of="${bin_path}" bs=1 conv=notrunc seek="${file_offset}"
  done
}

enable_leader_pass_dlc () {
  if [[ ! -d "${depot1_directory}" ]]; then
    echo "Error: Civ 6 Windows content depot directory not found; cannot enable Leader Pass DLC" >&2
    return
  fi

  if [[ ! -d "${depot2_directory}" ]]; then
    echo "Error: Civ 6 Windows executable depot directory not found; cannot enable Leader Pass DLC" >&2
    return
  fi

  if ! md5sum -c --quiet <(printf '%s\n' "0c88070f2b1c60815437dad9055d891a  ${depot2_directory}/Base/Binaries/Win64Steam/CivilizationVI.exe"); then
    echo "Error: Civ 6 Windows binary does not match; cannot enable Leader Pass DLC" >&2
    return
  fi

  if [[ -d "${game_directory}/steamassets/dlc/greatbuilders" ]]; then
    echo "Great Builders already enabled"
  else
    echo "Enabling Great Builders"
    pushd "${depot1_directory}" >/dev/null
    cp -r DLC/GreatBuilders "${game_directory}/steamassets/dlc/"
    mv "${game_directory}/steamassets/dlc/GreatBuilders" "${game_directory}/steamassets/dlc/greatbuilders"
    cp Base/Assets/Civ6_8b5def3d1217ce5c.xml "${game_directory}/steamassets/base/assets/civ6_8b5def3d1217ce5c.xml"
    cp Base/Assets/Text/en_US/GreatBuilders_PackageText.xml "${game_directory}/steamassets/base/assets/text/en_us/greatbuilders_packagetext.xml"
    popd > /dev/null

    find "${depot1_directory}/DLC/GreatBuilders" -iname '*.blp' \
      -exec sh -c '
        relative=${1#"$2"/}
        ./scripts/re-sign-blp.sh "$1" "$3/$relative"
      ' sh {} "${depot1_directory}/DLC/GreatBuilders" \
        "${game_directory}/steamassets/dlc/greatbuilders" \;

    find "${game_directory}/steamassets/dlc/greatbuilders" -depth -name '*[A-Z]*'|sed -n 's/\(.*\/\)\(.*\)/mv -n -T "\1\2" "\1\L\2"/p'|sh

    # Fixes these errors in Modding.log when using ModInUse in Criteria:
    #   [945607.272] ERROR: Unhandled criterion.
    #   [945607.272] ERROR: Error checking criteria, malformed?
    sed -i 's/ModInUse/ModIsEnabled/' "${game_directory}/steamassets/dlc/greatbuilders/greatbuilders.modinfo"
  fi

  if [[ -d "${game_directory}/steamassets/dlc/greatnegotiators" ]]; then
    echo "Great Negotiators already enabled"
  else
    echo "Enabling Great Negotiators"
    pushd "${depot1_directory}" >/dev/null
    cp -r DLC/GreatNegotiators "${game_directory}/steamassets/dlc/"
    mv "${game_directory}/steamassets/dlc/GreatNegotiators" "${game_directory}/steamassets/dlc/greatnegotiators"
    find "${game_directory}/steamassets/dlc/greatnegotiators" -depth -name '*[A-Z]*'|sed -n 's/\(.*\/\)\(.*\)/mv -n -T "\1\2" "\1\L\2"/p'|sh
    cp Base/Assets/Civ6_bb0f61349c2e040c.xml "${game_directory}/steamassets/base/assets/civ6_bb0f61349c2e040c.xml"
    cp Base/Assets/Text/en_US/GreatNegotiators_PackageText.xml "${game_directory}/steamassets/base/assets/text/en_us/greatnegotiators_packagetext.xml"
    popd > /dev/null
  fi

  if [[ -d "${game_directory}/steamassets/dlc/greatwarlords" ]]; then
    echo "Great Commanders already enabled"
  else
    echo "Enabling Great Commanders"
    pushd "${depot1_directory}" >/dev/null
    cp -r DLC/GreatWarlords "${game_directory}/steamassets/dlc/"
    mv "${game_directory}/steamassets/dlc/GreatWarlords" "${game_directory}/steamassets/dlc/greatwarlords"
    cp Base/Assets/Civ6_8859b6bdb6d3ca0f.xml "${game_directory}/steamassets/base/assets/civ6_8859b6bdb6d3ca0f.xml"
    cp Base/Assets/Text/en_US/GreatWarlords_PackageText.xml "${game_directory}/steamassets/base/assets/text/en_us/greatwarlords_packagetext.xml"
    popd > /dev/null

    find "${depot1_directory}/DLC/GreatWarlords" -iname '*.blp' \
      -exec sh -c '
        relative=${1#"$2"/}
        ./scripts/re-sign-blp.sh "$1" "$3/$relative"
      ' sh {} "${depot1_directory}/DLC/GreatWarlords" \
        "${game_directory}/steamassets/dlc/greatwarlords" \;

    find "${game_directory}/steamassets/dlc/greatwarlords" -depth -name '*[A-Z]*'|sed -n 's/\(.*\/\)\(.*\)/mv -n -T "\1\2" "\1\L\2"/p'|sh

    # Tokugawa has an effect only available in Gathering Storm. In Windows they added this
    # to the base game core library but not in Linux.
    #
    # Prevent database files from being loaded that refer to the effect
    sed -i 's/<RuleSetInUse>.*<\/RuleSetInUse>/<RuleSetInUse>RULESET_EXPANSION_2<\/RuleSetInUse>/' "${game_directory}/steamassets/dlc/greatwarlords/greatwarlords.modinfo"
    # Prevent Tokugawa from being selectable in the Create Game screen
    sed -i '/LOC_CIVILIZATION_JAPAN_NAME/ { /Expansion2_Players/!d; }' "${game_directory}/steamassets/dlc/greatwarlords/data/greatwarlords_configdata.xml"
    # Nader Shah also needs to be pervented from being selectable, otherwise the
    # "GreatWarlords" criteria in the modinfo file may be met, which will try to pull in
    # the effect mentioned above
    sed -i '/LOC_CIVILIZATION_PERSIA_NAME/ { /Expansion2_Players/!d; }' "${game_directory}/steamassets/dlc/greatwarlords/data/greatwarlords_configdata_nadershah.xml"

    sed -i 's/ModInUse/ModIsEnabled/' "${game_directory}/steamassets/dlc/greatwarlords/greatwarlords.modinfo"
  fi

  if [[ -d "${game_directory}/steamassets/dlc/rulersofchina" ]]; then
    echo "Rulers of China already enabled"
  else
    echo "Enabling Rulers of China"
    pushd "${depot1_directory}" >/dev/null
    cp -r DLC/RulersOfChina "${game_directory}/steamassets/dlc/"
    mv "${game_directory}/steamassets/dlc/RulersOfChina" "${game_directory}/steamassets/dlc/rulersofchina"
    cp Base/Assets/Civ6_a7357e9c33d86cee.xml "${game_directory}/steamassets/base/assets/civ6_a7357e9c33d86cee.xml"
    cp Base/Assets/Text/en_US/RulersOfChina_PackageText.xml "${game_directory}/steamassets/base/assets/text/en_us/rulersofchina_packagetext.xml"
    popd > /dev/null

    find "${depot1_directory}/DLC/RulersOfChina" -iname '*.blp' \
      -exec sh -c '
        relative=${1#"$2"/}
        ./scripts/re-sign-blp.sh "$1" "$3/$relative"
      ' sh {} "${depot1_directory}/DLC/RulersOfChina" \
        "${game_directory}/steamassets/dlc/rulersofchina" \;

    find "${game_directory}/steamassets/dlc/rulersofchina" -depth -name '*[A-Z]*'|sed -n 's/\(.*\/\)\(.*\)/mv -n -T "\1\2" "\1\L\2"/p'|sh
  fi

  if [[ -d "${game_directory}/steamassets/dlc/rulersofengland" ]]; then
    echo "Rulers of England already enabled"
  else
    echo "Enabling Rulers of England"
    pushd "${depot1_directory}" >/dev/null
    cp -r DLC/RulersOfEngland "${game_directory}/steamassets/dlc/"
    mv "${game_directory}/steamassets/dlc/RulersOfEngland" "${game_directory}/steamassets/dlc/rulersofengland"
    cp Base/Assets/Civ6_835404b0e4d208ca.xml "${game_directory}/steamassets/base/assets/civ6_835404b0e4d208ca.xml"
    cp Base/Assets/Text/en_US/RulersOfEngland_PackageText.xml "${game_directory}/steamassets/base/assets/text/en_us/rulersofengland_packagetext.xml"
    popd > /dev/null

    find "${depot1_directory}/DLC/RulersOfEngland" -iname '*.blp' \
      -exec sh -c '
        relative=${1#"$2"/}
        ./scripts/re-sign-blp.sh "$1" "$3/$relative"
      ' sh {} "${depot1_directory}/DLC/RulersOfEngland" \
        "${game_directory}/steamassets/dlc/rulersofengland" \;

    find "${game_directory}/steamassets/dlc/rulersofengland" -depth -name '*[A-Z]*'|sed -n 's/\(.*\/\)\(.*\)/mv -n -T "\1\2" "\1\L\2"/p'|sh
  fi

  if [[ -d "${game_directory}/steamassets/dlc/rulersofthesahara" ]]; then
    echo "Rulers of the Sahara already enabled"
  else
    echo "Enabling Rulers of the Sahara"
    pushd "${depot1_directory}" >/dev/null
    cp -r DLC/RulersOfTheSahara "${game_directory}/steamassets/dlc/"
    mv "${game_directory}/steamassets/dlc/RulersOfTheSahara" "${game_directory}/steamassets/dlc/rulersofthesahara"
    cp Base/Assets/Civ6_bc83daa5228c0a97.xml "${game_directory}/steamassets/base/assets/civ6_bc83daa5228c0a97.xml"
    cp Base/Assets/Text/en_US/RulersOfTheSahara_PackageText.xml "${game_directory}/steamassets/base/assets/text/en_us/rulersofthesahara_packagetext.xml"
    popd > /dev/null

    find "${depot1_directory}/DLC/RulersOfTheSahara" -iname '*.blp' \
      -exec sh -c '
        relative=${1#"$2"/}
        ./scripts/re-sign-blp.sh "$1" "$3/$relative"
      ' sh {} "${depot1_directory}/DLC/RulersOfTheSahara" \
        "${game_directory}/steamassets/dlc/rulersofthesahara" \;

    find "${game_directory}/steamassets/dlc/rulersofthesahara" -depth -name '*[A-Z]*'|sed -n 's/\(.*\/\)\(.*\)/mv -n -T "\1\2" "\1\L\2"/p'|sh

    # File is misspelled in the upstream DLC
    mv "${game_directory}/steamassets/dlc/rulersofthesahara/data/rulersothesahara_removedata.xml" "${game_directory}/steamassets/dlc/rulersofthesahara/data/rulersofthesahara_removedata.xml"
  fi
}

enable_julius_caesar () {
  if [[ ! -d "${depot1_directory}" ]]; then
    echo "Error: Civ 6 Windows content depot directory not found; cannot enable Julius Caesar" >&2
    return
  fi

  if ! yq --version | grep -q mikefarah; then
    echo "Error: yq (https://github.com/mikefarah/yq/) not installed; cannot enable Julius Caesar" >&2
    return
  fi

  if [[ -d "${game_directory}/steamassets/dlc/juliuscaesar" ]]; then
    echo "Julius Caesar already enabled"
  else
    echo "Enabling Julius Caesar"

    pushd "${depot1_directory}" >/dev/null
    cp -r DLC/JuliusCaesar "${game_directory}/steamassets/dlc/"
    mv "${game_directory}/steamassets/dlc/JuliusCaesar" "${game_directory}/steamassets/dlc/juliuscaesar"
    find "${game_directory}/steamassets/dlc/juliuscaesar" -depth -name '*[A-Z]*'|sed -n 's/\(.*\/\)\(.*\)/mv -n -T "\1\2" "\1\L\2"/p'|sh
    cp Base/Assets/Text/en_US/JuliusCaesar_PackageText.xml "${game_directory}/steamassets/base/assets/text/en_us/juliuscaesar_packagetext.xml"
    popd > /dev/null

    # EFFECT_ADJUST_UNIT_NO_BARB_XP_LIMIT modifier doesn't exist in the Linux game core;
    # it seems to have only been added to Windows, so remove it
    yq -p=xml -o=xml --xml-attribute-prefix='+@' -i '
      (.GameInfo |= del(.DynamicModifiers))
      | del(.GameInfo.Types[] | select((.Row | tag) == "!!map") | select(.Row["+@Type"] == "MODIFIER_PLAYER_UNITS_ADJUST_UNIT_NO_BARB_XP_LIMIT"))
      | del(.GameInfo.Modifiers.Row[] | select(.ModifierId == "TRAIT_CAESAR_NO_XP_LIMIT"))
      | del(.GameInfo.ModifierArguments.Row[] | select(.ModifierId == "TRAIT_CAESAR_NO_XP_LIMIT"))
      | del(.GameInfo.TraitModifiers.Row[] | select(."+@ModifierId" == "TRAIT_CAESAR_NO_XP_LIMIT"))
    ' "${game_directory}/steamassets/dlc/juliuscaesar/data/juliuscaesar_leaders.xml"
  fi
}

# https://www.pcgamingwiki.com/wiki/Sid_Meier%27s_Civilization_VI
echo "Skip intro logo videos"
movie_directory="${game_directory}/steamassets/base/platforms/windows/movies"
mv "${movie_directory}/bink2_aspyr_logo_black_white_1080p_30fps.bk2" "${movie_directory}/bink2_aspyr_logo_black_white_1080p_30fps.bk2.bak" 2>/dev/null || true
cp assets/blank.bk2 "${movie_directory}/logo_2kfiraxis.bk2"

echo "Allow multiplayer scenarios in singleplayer"
# These aren't very interesting, just minor gameplay tweaks with different victory conditions
# base_scenario_directory="${game_directory}/steamassets/base/assets/scenarios"
# sed -i 's/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/' "${base_scenario_directory}/ancientrivalsscenario/ancientrivalsscenario_config.xml"
# sed -i 's/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/' "${base_scenario_directory}/ancientrivalsscenario/ancientrivalsscenario.modinfo"
# sed -i 's/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/' "${base_scenario_directory}/coldwarscenario/coldwarscenario_config.xml"
# sed -i 's/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/' "${base_scenario_directory}/coldwarscenario/coldwarscenario.modinfo"
# sed -i 's/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/' "${base_scenario_directory}/napoleonscenario/napoleonscenario_config.xml"
# sed -i 's/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/' "${base_scenario_directory}/napoleonscenario/napoleonscenario.modinfo"
# sed -i 's/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/' "${base_scenario_directory}/religiouscombatscenario/religiouscombatscenario_config.xml"
# sed -i 's/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/' "${base_scenario_directory}/religiouscombatscenario/religiouscombatscenario.modinfo"
dlc_scenario_directory="${game_directory}/steamassets/dlc"
sed -i 's/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/' "${dlc_scenario_directory}/civroyalescenario/civroyalescenario.modinfo"
sed -i 's/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/' "${dlc_scenario_directory}/civroyalescenario/data/civroyalescenario_config.xml"
sed -i 's/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/' "${dlc_scenario_directory}/piratesscenario/data/piratesscenario_config.xml"
sed -i 's/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/' "${dlc_scenario_directory}/piratesscenario/piratesscenario.modinfo"
sed -i 's/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/' "${dlc_scenario_directory}/warmachinescenario/data/warmachinescenario_config.xml"
sed -i 's/<SupportsSinglePlayer>0<\/SupportsSinglePlayer>/<SupportsSinglePlayer>1<\/SupportsSinglePlayer>/' "${dlc_scenario_directory}/warmachinescenario/warmachinescenario.modinfo"

lua_patch "${game_directory}/Civ6"
enable_leader_pass_dlc
enable_julius_caesar
