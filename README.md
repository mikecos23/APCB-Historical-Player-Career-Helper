# APCB Historical Player Career Helper

**A free, unofficial Windows companion for Action! PC Baseball 2027.** Open a player's **Statistics and Ratings** window in the game to see his historical career alongside your replay. The helper follows your player selection, so you can move from a rookie to a veteran without typing names or searching another database.

[**Version 2.10.12.6 · Release and files**](https://github.com/mikecos23/APCB-Historical-Player-Career-Helper/releases/tag/v2.10.12.6) · [Screenshots](#screenshots) · [Installation](#installation) · [Controls](#controls) · [Troubleshooting](#troubleshooting)

> **Which ZIP do I need?** The complete 2.10.12.6 build is the 193.9 MiB attachment named `APCB-Historical-Player-Career-Helper-2.10.12.6.zip`. **Code → Download ZIP** and the automatic **Source code** downloads contain source and documentation only. They cannot run the helper on their own.

## New in 2.10.12.6

The new baseball-icon launcher checks the installation automatically. The helper prepares roster and historical indexes early and calculates replay WAR in the background to reduce the wait for the first player.

Extract the complete ZIP to a fresh Windows folder. Keep **Application** and **Data** beside **APCB Career Helper.exe**. Double-click the EXE to start. This build is unsigned. If Windows blocks it, keep protections enabled and read **Application → Security and Privacy.txt**.

## Replay features from 2.10.9

- Follow replay pace, workload, milestones and performance trends. Verified traded players get individual team lines and a combined season total.
- Explore experimental **Replay WAR** for hitters, fielders and pitchers. The helper estimates value from saved league totals and shows how the components contribute. Historical Baseball-Reference values stay separate.
- Open **View Options → Replay WAR leaderboards** to compare players by league or team. Choose **Offense only** to include DH-only players.
- Use **Replay data check** to review coverage, league balance and how sensitive defensive estimates are to Great/Poor plays. Defensive estimates are provisional. Park effects and relief leverage are excluded.

## Historical game logs

Open **Game Logs** beside Fielding to see historical batting or pitching lines for the selected regular season. Use **Show batting** or **Show pitching** when both are available.

- **Running totals** show season rates through each game. Choose **View Options → Extra season totals** for the counting stats.
- **Splits** groups games by month, home or away, opponent, club, park, half or pitching role. Combine filters with dates or the last 7, 15 or 30 matching appearances.
- **Splits → Highlights** shows standout games and streaks. Double-click a highlight to inspect the games behind it.
- **Coverage** compares six log totals with the original season table. The offline Retrosheet logs span 1895–2025 where available. Missing records and historical scoring differences can affect totals. The helper hides streaks when coverage or game order is uncertain.

## Screenshots

These examples come from a 1986 replay in version 2.1.0. Select any screenshot to see the full-size stats.

**Batting · Don Mattingly, New York Yankees**

After 86 team games, Mattingly has 84 RBI. The replay projects 158 over a full season, 45 more than his actual 113.

![Don Mattingly’s projected RBI and 1982–86 batting record](docs/screenshots/mattingly.jpg)

**Pitching · Roger Clemens, Boston Red Sox**

Clemens has a 2.14 ERA in the replay against 2.48 in 1986. The comparison also shows his strikeout rate rising from 8.4 to 9.1 per nine innings.

![Roger Clemens’s replay pitching line, 1986 awards and career totals](docs/screenshots/clemens.jpg)

<details>
<summary>More batting examples · Wade Boggs and Tony Gwynn</summary>

**Wade Boggs · Boston Red Sox** — Compare his .433 replay on-base percentage with his actual .453.

![Wade Boggs’s batting record and on-base percentage comparison](docs/screenshots/boggs.jpg)

**Tony Gwynn · San Diego Padres** — Follow stolen bases and caught stealing alongside hits and run production.

![Tony Gwynn’s replay with 24 steals and 12 caught stealing](docs/screenshots/gwynn.jpg)

</details>

<details>
<summary>More pitching examples · John Tudor and Nolan Ryan</summary>

**John Tudor · St. Louis Cardinals** — A projected 280 innings helps explain why Tudor is on pace for 42 more strikeouts than he recorded in 1986.

![John Tudor’s projected workload and strikeout totals](docs/screenshots/tudor.jpg)

**Nolan Ryan · Houston Astros** — Trace Ryan’s uniform numbers across three teams and compare his Houston seasons with his years in California.

![Nolan Ryan’s uniform history and pitching totals through 1986](docs/screenshots/ryan.jpg)

</details>

## What you can do

| View | What to look for |
| --- | --- |
| Career stats | Compare batting, pitching and fielding by season. See separate team stints, combined season totals and career totals. |
| Replay scoreboard | Read Replay, Projected, Variance and Actual side by side. See how playing time affects the comparison. |
| Player profile | Check age, team, position, season highlights, biographical notes, nicknames and uniform number history. |
| Career value | Explore bWAR, available dWAR and peak seasons. Turn on optional WAR shading to spot standout years. |
| Postseason | See series opponents, player statistics and relevant postseason awards. |
| Career events | Follow transactions, milestones, honors, league titles and award voting. |

**Replaying an older season?** Leave **Limit career to** enabled in **View Options** to keep later career results out of view. Turn it off to explore the full career.

## Installation

You need a Windows PC or Windows virtual machine with Action! PC Baseball 2027 installed, Windows PowerShell 5.1 and .NET Framework 4.8. The helper is a separate application. The game, purchased seasons, player photos and team logos are not included.

1. Open the [2.10.12.6 release](https://github.com/mikecos23/APCB-Historical-Player-Career-Helper/releases/tag/v2.10.12.6). Under **Assets**, choose the complete package identified above.
2. In File Explorer, right-click the downloaded ZIP and choose **Extract All**. Use a new writable folder outside the game installation, such as `Documents\APCB Helper\2.10.12.6`.
3. Open the extracted folder. Keep the ZIPs **inside** it, including `history.zip`, `profiles.zip` and `season-stories.zip`, intact. The complete package needs no separate database import.
4. Start Action! PC Baseball 2027 and open your league. Double-click **APCB Career Helper.exe** in the helper folder.
5. Open a player's **Statistics and Ratings** window in APC. The helper should display that player. A waiting window before you select a player is normal.

The helper reads historical data locally. Optional external links require internet access. Some game integration features look under `C:\dksports-data\baseball`, even when you install the helper elsewhere.

**Custom data folder?** The helper checks standard locations on local drives. If prompted, select the folder containing `BaseballSetup.dat` while your league is open. Use **Settings → Locate APC Data Folder** to change it. The helper remembers your choice in `%LOCALAPPDATA%\APC Career Card\apc-folder.txt`. **Use automatic detection** clears that choice and scans again.

**Upgrading?** Keep the previous folder until you have tested the new build. If you edited nicknames, back up `nickname-overrides.csv` and copy it into the new **Application** folder before launching.

## Controls

| Control | Action |
| --- | --- |
| **F6 / Shift+F6** | Next or previous historical story in Player Profile. |
| **F7 / Shift+F7** | Next or previous replay insight below the scoreboard. |
| **F4** | Hide or restore player details while keeping the replay scoreboard visible. |
| **Stats Focus** / **Esc** | Give the career table more room, then restore the previous view. |
| **Prev** / **Next** or **Shift + mouse wheel** | Move horizontally through wide stat tables. |
| **A−** / **A+** / **100%** | Change the table text size or reset it. |
| **All Stats** | Choose a column preset or customize the columns. |
| **View Options** | Manage replay visibility, career cutoff and other display preferences. |
| **Settings** | Select the APC data folder, restore automatic detection or change appearance, including team colors and optional WAR shading. |

## Reading replay results

A projection estimates the finish at the current pace. For example, 10 home runs after 40 team games projects to about 40 over a 160-game schedule. **Variance** compares the projection with the historical season. A player receiving more at-bats can exceed his real-life total even at a similar home-run rate. Check projected workload and Replay Insight together.

A dash means a value is unavailable. If the helper cannot verify team games played, counting-stat projections can be blank while rate comparisons remain available. Early projections can change substantially.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Missing history or profile files | Confirm you extracted the complete release asset. The launcher and internal ZIPs should be together. |
| The helper does not start | Check `%LOCALAPPDATA%\APC Career Card\startup.log` and confirm Windows permits the required script hosts. |
| The player does not appear | Open the player's Statistics and Ratings window. For a mismatch, note the exact name, team, season and league type. |
| Missing photos or logos | Check the game's local artwork assignments and data location. Historical coverage and available artwork vary. |

Open **Application** and double-click **Check Installation.cmd** to verify 64 file checksums and run the bundled diagnostics. The tests use temporary files and leave your saves alone. To check the original download, run the following in its download folder.

```powershell
Get-FileHash -Algorithm SHA256 '.\APCB-Historical-Player-Career-Helper-2.10.12.6.zip'
```

Expected SHA-256 for the 203,324,175-byte release asset

```text
fddc83ce80162df984527d51bed11b5908f7ae517510f1aac77eec055aecf7bf
```

For a bug report, include the helper version, Windows version, player, season, league type and steps to reproduce. Remove personal paths and private information from screenshots or logs. Please leave game files and saves out of public reports.

## Credits and project status

> The information used here was obtained free of charge from and is copyrighted by Retrosheet. Interested parties may contact Retrosheet at "www.retrosheet.org".

- [SABR and the Lahman Baseball Database](https://sabr.org/lahman-database/) — historical baseball records
- [Retrosheet](https://www.retrosheet.org/) — transactions, milestones and biographical records
- [Baseball-Reference](https://www.baseball-reference.com/) — historical WAR data
- [Baseball Almanac](https://www.baseball-almanac.com/baseball_uniform_numbers.shtml) — historical uniform assignments
- [Chadwick Baseball Bureau register](https://github.com/chadwickbureau/register) — selected and linked records under [ODC-By 1.0](https://opendatacommons.org/licenses/by/1-0/)
- [Wikidata](https://www.wikidata.org/wiki/Wikidata:Licensing) — structured nickname data under CC0

See the bundled source notes for additional credits. This independent hobby project is unaffiliated with Dave Koch Sports, MLB, its clubs or the listed providers. Historical records may be incomplete. Public access does not grant a blanket license to redistribute third-party material. [The 2.1.0 redistribution review](https://github.com/mikecos23/ActionPCBaseballPlayerViewer/blob/apcb-helper-2.1.0/REDISTRIBUTION-AUDIT.md) identified unresolved permissions for parts of the full package.
