VainSabers is a blursaber mod for beat saber, like ReeSabers but worse.

![image](/images/vainsabers-cover.png)

This is somewhat buggy in its current state. It works well once you get it going and all configured.

`VainSabers` is the source project, which has the main mod code. `VainSabers asset creation` is the unity project used to create the asset bundle used, and also has some code adapted from the mod to help visualize stuff.

### Supported Beat Saber versions

Separate builds support **1.40.8**, **1.44.1**, and **1.47.0**. Install the build matching your game version. The default build target remains 1.40.8.

Build against a modded installation of the matching game version. Each manifest requires these minimum dependency versions within the same major release.

| Beat Saber | BSIPA | BSML | SiraUtil |
| --- | --- | --- | --- |
| 1.40.8 | 4.3.0 | 1.12.5 | 3.2.1 |
| 1.44.1 | 4.3.6 | 1.14.1 | 3.3.1 |
| 1.47.0 | 4.3.8 | 1.14.4 | 3.5.2 |

```sh
dotnet publish VainSabers -c Release -r win-x64 -p:GameVersion=1.40.8 -p:BeatSaberDir="/path/to/BSInstances/1.40.8" -p:DisableCopyToGame=true
dotnet publish VainSabers -c Release -r win-x64 -p:GameVersion=1.44.1 -p:BeatSaberDir="/path/to/BSInstances/1.44.1" -p:DisableCopyToGame=true
dotnet publish VainSabers -c Release -r win-x64 -p:GameVersion=1.47.0 -p:BeatSaberDir="/path/to/BSInstances/1.47.0" -p:DisableCopyToGame=true
```

With PowerShell, build all three versions and collect their release zips using:

```powershell
./BuildAll.ps1 -BSInstancesDir "/path/to/BSInstances"
```

Build outputs are isolated under `VainSabers/bin/<game-version>/<configuration>/`. The script copies release zips into `ReleaseVers/` without changing your local project settings or installed mods.

If you would like to see features added, please drop a suggestion in the discord server.
If you personally want to help, feel free to make pull requests.

### AI was used to help with developing this mod.
Further: Major architecture and systems were designed by a human (me) and implementation was AI-assisted, human-reviewed, tested, and tweaked if necessary.
If this bothers you, you are free to not use this mod.
