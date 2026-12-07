Various fixes and workarounds for Sid Meier's Civilization: VI on Linux

📌 [See my other Civ projects here](https://github.com/search?q=user%3Abmaupin+topic%3Acivilization&type=Repositories)

💡 Much of the information here may also apply to the Steam Deck

## Features

👉 As the Linux version suffers from many issues and is not maintained by Aspyr or Firaxis, in most cases it's probably better to use the Windows version in Proton instead of the native Linux version

- Skips intro logo videos
- Enables multiplayer scenarios for singleplayer
- Applies patch to [fix Lua.log on Linux](docs/lua-log-fix.md)
- Enables [Leader Pass DLC](https://civilization.fandom.com/wiki/Civilization_VI:_Leader_Pass) in Linux (you must own it)
  - Since this wasn't designed for Linux, there are some limitations:
    - Tokugawa and Nader Shah are only available with Gathering Storm ruleset
- Enables Julius Caesar DLC in Linux
  - The effect that gives full XP from barbarians has been removed as it was never added to the Linux game core

## Usage

#### (Optional) Prerequisites

If you own [Leader Pass DLC](https://civilization.fandom.com/wiki/Civilization_VI:_Leader_Pass) and wish to enable it on Linux (this also applies to Julius Caesar):

1. Open Steam

1. Download the Civ 6 Windows exe depot
   1. Go here in a web browser: https://steamdb.info/depot/289072/manifests/

   1. In the list of manifests, find the one from _19 November 2026_ (with _ManifestID_ _63715450386316300_)

   1. Click on the copy icon to the right of the manifest

   1. In the popup, click _Open Steam console_

   1. Press Ctrl+V to paste the command from your clipboard and press Enter to run it

   1. Wait for the download to finish; it will give you the location of the files

1. Download the Civ 6 Windows content depot
   1. Go here in a web browser: https://steamdb.info/depot/289071/manifests/

   1. Click on the copy icon to the right of the top manifest

   1. In the popup, click _Open Steam console_

   1. Press Ctrl+V to paste the command from your clipboard and press Enter to run it

   1. Wait for the download to finish
