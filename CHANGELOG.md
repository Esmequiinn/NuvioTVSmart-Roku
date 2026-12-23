# Changelog

All notable changes to Nuvio TV for Roku are listed here. This changelog only covers the Roku channel.

**English** · [Español](CHANGELOG.es.md)

## [0.2.2] - 2026-12-22

### Added
- **Diagnostics** in **Settings → About → Diagnostics**: shows your Roku model, Roku OS, network, free memory and the channel's log, newest first. Press OK to see only errors and warnings. It's only read when you open it, so it doesn't use memory or processor while you use the app. The log now also notes which source started playing, player errors, crashes and which subtitles each add-on returned.
- **Library by category**: **My List** is split into **Movies**, **Series** and the other types you save (like TV channels), so you don't have to look through everything.
- **Profiles created on the Roku are saved to your Nuvio account** when you're signed in, so they show up in Nuvio on your other devices. Changing a profile's name or color and deleting it also syncs. With a Nuvio account you can have up to 6 profiles, and the main one can't be deleted.
- **Create and edit collections** from the phone page, in the new **Collections** tab: create collections, add folders, change their name, cover, emoji and shape, add catalogs from your addons, reorder everything and pin a collection to the top of Home. If you're signed in, the changes are saved to your Nuvio account in the profile you're using. You can find it in **Settings → Content & Discovery → Create and edit collections**.
- **"External" tag in the subtitles menu**: subtitles that don't come inside the video (from the addon, the server or OpenSubtitles) now say "External", so you can tell them apart from the built-in ones. By [@mackay508](https://github.com/mackay508) ([PR #50](https://github.com/Esmequiinn/NuvioTVSmart-Roku/pull/50)).
- **Season posters** in **Settings → Layout → Series page**: the seasons of a series show as posters instead of text tabs, like in Nuvio. The posters come from the addon or from TMDB, and if a season has none, the series poster is used. Off by default, and it syncs with your Nuvio account.

### Changed
- **Subtitles that match your file better**: when a source starts, the channel asks the subtitle add-ons (and OpenSubtitles) again with the file's name, size and hash when the add-on provides them, like Nuvio does. This helps them return subtitles made for that exact release, which should be out of sync less often. If an add-on doesn't accept that data, the channel asks it the usual way.
- **Screen**: Roku doesn't let apps zoom or stretch the video, and the old **Light zoom** option showed lines on some TVs, so it was removed. **Screen** in the player now explains how to change the picture size, and on Roku TVs pressing * while watching opens the TV's own picture menu.
- On the movie and series page, the buttons next to **Play** or **Resume** now show only their icon, and each one opens up with its name when you move to it. They always fit in one row, so **My List** no longer drops to a second line.
- **Preferred subtitles** now default to **System** (your Roku's language) instead of Spanish, and **System** is now an option in **Settings → Playback → Preferred subtitles**. If you had Spanish, it changes to System once. If you want Spanish, choose it again. By [@mackay508](https://github.com/mackay508) ([PR #49](https://github.com/Esmequiinn/NuvioTVSmart-Roku/pull/49)).
- The log page (`http://YOUR_ROKU_IP:8888/log`) notes when picking subtitles or the player takes more than half a second, to help find subtitles that show up late. By [@mackay508](https://github.com/mackay508) ([PR #46](https://github.com/Esmequiinn/NuvioTVSmart-Roku/pull/46)).
- Tasks that load things in the background no longer make the screen wait every time they read your data, and the channel checks where its saved files are once when it starts. This should make the channel feel smoother while things load. Based on [PR #48](https://github.com/Esmequiinn/NuvioTVSmart-Roku/pull/48) by [@mackay508](https://github.com/mackay508).

### Fixed
- On the series page, when an episode has a very long name, the play button now shows only the season and episode (like **Play  S1:E1**) instead of a long, cut-off name. The trailer also no longer starts by itself while you browse the seasons, episodes or tabs below, which hid them and made the season posters look wrong.
- In the player, the last source in the **Sources** panel was always cut off at the bottom. Now it shows complete.
- **Movies and episodes in .ts format** now play much better. The channel streams the file through a small server inside the Roku, so it starts and jumps without long waits:
  - All the audio tracks of the file show up in **Audio tracks**, and the channel starts with the one in your audio language.
  - Fast forward and rewind jump straight to that point, without pixelated images, and the progress bar shows the real time.
  - If a link doesn't allow it, the channel plays it the usual way.

## [0.2.1] - 2026-12-14

### Added
- **24-hour clock** in **Settings → Playback**. It changes every clock in the channel: the player, the time a movie ends, and Live TV and its guide. It's off by default. Idea by [@mackay508](https://github.com/mackay508) ([PR #43](https://github.com/Esmequiinn/NuvioTVSmart-Roku/pull/43)).
- **Full release date** in **Settings → Layout → Movie page**: the movie page shows the full release date (for example "5 Dec 2025") instead of only the year. It's on by default, like in Nuvio, and it syncs with your Nuvio account.

### Changed
- **Nuvio TV is now on the [Roku Channel Store](https://channelstore.roku.com/details/ecc53316c7c9f9a329cd5c50a61d9e13:037650bde6a51ccb99e22852d4b0b62e/nuvio-tv).** You can also find it by searching "Nuvio TV" in the Streaming Store on your Roku. The store has the regular edition and it updates by itself. After each update you'll see a "Nuvio TV was updated" notice with what's new, instead of the notice that asks you to download a zip. Sideloaded versions, like the IPTV editions, keep the usual new version notice.
- If you open a movie or series from Roku search or from another place on your Roku, the channel opens its details page. It never starts playing by itself.
- Text boxes like Search use the standard Roku keyboard, so on remotes with a microphone you can also type with your voice.
- The log page (`http://YOUR_ROKU_IP:8888/log`) now notes when the Roku warns that it's running low on memory.

## [0.2.0] - 2026-11-30

### Added
- **IPTV Lite edition** (a third, optional zip: `NuvioTV-Roku-<version>-IPTV-Lite.zip`), for people with very big IPTV accounts (thousands of channels) whose Roku freezes or closes the channel. The regular IPTV edition stays the same; everything below only applies to Lite:
  - The guide of Xtream accounts loads channel by channel from your provider while you browse (only the channels on screen), instead of downloading the whole guide, which for big accounts can weigh hundreds of MB and fill the Roku's memory. Other guides are limited to 40 MB and to what the Roku's free memory can hold.
  - Channels, the guide and the IPTV movies are prepared in small steps with short pauses, so the screen keeps responding, and the guide and movies wait until the channels are on screen.
  - Movies and series from M3U playlists and Xtream accounts still load and play. It keeps up to 6,000, and a movie group is only skipped if it's so big it would fill the Roku's memory.
  - Always uses the Light performance mode and doesn't show the channel rows on the home screen, so Live TV only loads when you open it.
  - It keeps your saved channel list if the movies didn't finish loading, stops an older load if the channels start loading twice, deletes guide files left behind by a crash, always shows the **Live TV** tab on the phone page, and writes each loading step to the log.
  - Install only one of the zips.
- **Jellyfin, Emby and Plex libraries**: the home rows of your server now end with **See all** when the library has more titles, and **Library** has a new **Your servers** row. Both open the whole library in a grid, sorted A to Z. Before, you only saw the newest titles of each library, as many as fit in one row. Thanks to nfg177 and Retro-Modded for reporting it.
- **Share an IPTV list with the profiles you choose**: in **Settings → Live TV**, open your list and pick **Share with profiles**. You can tick each profile one by one instead of sharing it with all of them. Lists you had already shared stay shared with everyone until you change them.
- **Settings → Advanced → Performance mode** (Automatic, Light, Normal). Light downloads fewer things at once and prepares fewer posters ahead of time, for slower Rokus; picture and video quality stay the same. Automatic turns it on by itself on older Rokus or if the screen gets stuck several times.

### Fixed
- **The channel felt slow and could close by itself about 40 seconds after picking a profile.** Every time the home rows changed (like Continue Watching updating), the channel loaded the whole home again, over and over, until the Roku closed it. Now the home loads once. Thanks to **@Tvpstone** for finding it (PR #42).
- **Trakt, Simkl and MDBList are now separate for each profile.** Connecting one of them in a profile connected it in every profile, so what other people watched on the Roku went to your account. Now each profile has its own connections. When you update, the accounts you already had stay in the main profile (the one linked to your Nuvio account, or the first one); the other profiles start without them and can connect their own. MDBList, TMDB and debrid keys also come from each profile's own Nuvio account settings, like in Nuvio TV; the TMDB and debrid keys you already had are copied to every profile. Trakt and Simkl can't come from the account because Nuvio TV keeps them only on each device, so each profile connects them once on the Roku.
- **Removing from Continue Watching** also removes it from your Nuvio account now, so it doesn't come back on the Roku or show up in the other Nuvio apps. If the Roku was offline it tries again on the next sync. Suggested next episodes you dismiss are only hidden on this Roku, because Nuvio keeps those per device too.
- **Links that redirect to an HLS video** (the link doesn't end in .m3u8) now open again: the channel checks what's behind the link and, if the video pieces are disguised, plays them through the same fix it already used for direct HLS links.
- **More like this**: the posters had dark corners painted over them to look rounded, which showed on top of the page background. Now they're really rounded, like the other posters.
- **Fusion badges from your Nuvio account** load more reliably: the channel now reads the badge pack you marked as active (not just the first one), understands the older way Nuvio saved them, and no longer erases badges you imported from your phone when your account has none.
- **Plex**: linking could fail right away with "The code expired" even after plex.tv/link said the device was activated. Plex's link codes now have ids too big for the number type the channel was reading them with, so it was asking Plex for the wrong code. The id is now read exactly as Plex sends it.
- **Search**: you can now type long titles. The search box stopped at 25 letters, so something like "una navidad con dennis el travieso" got cut off.
- **IPTV edition**: loading your playlists, guide and IPTV movies in the background now gives the screen more room, so moving around the channel shouldn't lock up for a few seconds while they load.

### Changed
- **The app froze for 15 to 40 seconds right after the home screen was rebuilt** (after closing Settings, leaving the player, syncing or connecting an account, even while you were in Live TV). The first rows of the home screen were being handed to the screen while the part that loads catalogs was still busy, so every poster had to wait for it. Now those rows are built by the screen itself, and search results too, so nothing waits.
- **Moving through Settings is much faster.** Every time you moved between sections, the channel copied all the settings again, which on some Rokus made it freeze while going down the list. Turning options on and off is also faster. When you hold up or down on the section list, the options of each section are only drawn once you stop, so it no longer piles up and gets stuck.
- **Connecting Trakt, Simkl, MDBList, TorBox or Plex while the channel was syncing with Nuvio** could leave the code screen stuck and the sync half done. Now each one runs on its own.
- **Syncing with Nuvio only once when the channel opens.** It was syncing all profiles twice in a row (once when opening and again when choosing the profile), which loaded the Roku twice and rebuilt the home screen twice.
- Less work on the screen while a video plays and when you close the player.
- **Saved posters**: the channel now prepares only the posters near the rows you're on, and downloads fewer at the same time so catalogs and the guide load first. If a saved image was removed, it loads it from the internet again instead of showing it blank.
- **IPTV edition with big playlists**: when the channels finished loading, the whole app froze for many seconds (about 18 seconds on a Streaming Stick 4K), right after the home screen showed up or when going into Live TV. The channel list now reaches the screen in a much lighter form and groups are counted while loading, so it no longer locks up. The saved copy of your channels is also much lighter, so opening Live TV again is faster, and very big guides from Xtream providers stop downloading at a safe size instead of filling the Roku.
- **IPTV edition**: the favorite and recent channel rows on the home screen are only rebuilt when something in them changed, instead of every time channels or the guide finish loading (each rebuild could freeze the home screen for 1 to 3 seconds).
- **IPTV edition**: guide files of profiles you deleted are removed, and the guide only passes the shows that are still useful, so the channel list moves lighter.
- The log at `http://ROKU_IP:8888/log` is now kept when the channel closes or restarts by itself, so you can open it right after a crash. Each session starts with your Roku model, Roku OS and free memory, it writes down each step of loading IPTV channels and the guide, when the screen gets stuck it says which part of the app was running, and it also writes down when the screen gets stuck for more than 2 seconds and what you had just done, so freezes can be tracked down.

## [0.1.9] - 2026-11-23

### Added
- **IPTV edition: movies and series from your playlists.** The movies and series that come in your M3U playlists or Xtream accounts now show up on the home as rows called **IPTV - group name**, using the playlist's own posters, and they also show up in **Search** by name.
  - **See all**: when a group has more titles than fit in the row, the last card is **See all**, which opens the whole group in **Discover**, loading more as you scroll. Every group also shows up in **Discover** as a catalog.
  - The IPTV rows are listed in **Settings → Catalogs** like any other catalog, so you can hide them or move them up or down. Up to 40 IPTV rows show on the home at once; the rest are in Discover and Search.
  - **Right details**: when you open a title, the channel uses the TMDB id your Xtream provider sends when there is one. If there isn't, it looks up the title on TMDB (with your TMDB key, or Cinemeta if you don't have one), only for that title. That way it gets the right details, description, images and episodes like any other movie or series. If the title can't be found, it still opens with the playlist's name, poster and episodes so you can play it.
  - **Fix match**: if a title is matched to the wrong movie or series, press `*` on it and pick **Fix match**, type the name (and year if you want), and choose the right one from the list. Leave it empty or pick **Back to automatic** to undo it.
  - **Copies as sources**: when your playlists have the same movie more than once (4K, 1080p, Latino, subtitled, in different groups), it shows once in the rows and every copy shows up as its own **IPTV** source with its quality and language. Movies from your playlists also show up as **IPTV** sources when you open the same movie from any other catalog.
  - **Series episodes** are recognized however the playlist names them: S02E01, S2 E1, T2 E1, T02C01, 2x01, "Temporada 2 Capítulo 1" or "Season 2 Episode 1", so each episode shows up as an **IPTV** source on the right season and episode.
  - To keep the Roku from running out of space or freezing, up to 25,000 movies and episodes are kept per profile in small files (about 2 MB for a big playlist), and they're updated in the background together with your channels.

- **Screen zoom (both editions).** The player has a new **Screen** button next to Sources and Audio with **Original**, **Light zoom** and **Zoom (fill screen)**. Zoom makes the picture bigger to get rid of black bars, cutting a bit of the edges. In the IPTV edition it's in the `*` menu while you watch a channel. Each player remembers your choice. Roku doesn't let channels stretch (deform) the picture, so there's no stretch option.
- **IPTV edition: browse the guide from the channel bar.** While watching a channel, **Left** and **Right** move through the guide on the bottom bar: what was on before and what's coming next, with its day, time and description. Press **OK** on a show that hasn't started yet to set a reminder for it. It goes back to what's on now when the bar hides or you change channels. To switch between a channel's options, use **<<** and **>>** (rewind and fast-forward).

### Fixed
- **IPTV edition: channel menu while watching.** Roku TVs keep `*` for their own settings while a video fills the screen, so `*` only opened the channel's menu while the channel was loading. Now **Play/Pause** opens the channel's menu while you watch, also with the channel list open. `*` still works in the guide.
- **IPTV edition: guide after changing groups.** If you opened a group before the guide finished loading, the other groups could stay without guide until you restarted the channel. Now channels without guide are asked again by themselves, and a guide request that gets stuck is retried.
- **Continue Watching (IPTV edition)**: big playlists and guides can fill the Roku's storage, and the Roku then deletes other saved files, like your Continue Watching. That made the row disappear or take a long time to show up until you synced by hand. Now the row stays on the home, it syncs again by itself after your playlists and guide load, and it retries if the sync fails.
- **`*` button and starting playback (both editions)**: removed the diagnostic log that ran on every `*` press, the link check before playing waits 5 seconds again like in 0.1.7 instead of 10, and choosing a built-in subtitle no longer leaves the Roku's own captions setting changed: it goes back to how you had it when you close the player.
- **Resuming a movie or episode (both editions)**: on some Rokus, continuing where you left off showed a "Player error" ('Dot' Operator attempted with invalid BrightScript Component). It came from a diagnostic log added in 0.1.8; it's no longer written when resuming, and it can no longer stop playback on any Roku.
- **IPTV edition**: big M3U playlists no longer freeze the channel or send you back to the Roku home. The playlist is now saved and read in small pieces instead of all at once, and up to 20,000 live channels are loaded per playlist.
- **Plex**: after you enter the code, the screen now says it's looking for your servers instead of staying on "Waiting for approval". If your Plex account has no Plex Media Server, it tells you so (Nuvio connects to your own Plex Media Server, not to Plex's free movies and live TV).

## [0.1.8] - 2026-11-21

### Added
- **IPTV edition**, a second `.zip` in the same release (`NuvioTV-Roku-0.1.8-IPTV.zip`). It's the same channel with everything above plus a new **Live** spot in the side menu:
  - Add **M3U playlists** or **Xtream accounts** in **Settings → Live TV**, or from your phone on the setup page (`http://YOUR_ROKU_IP:8888`, **Live TV** tab). Each profile has its own playlists and can share them with the other profiles. If the playlist brings its own guide it's used by itself; you can also set your own XMLTV guide address for each playlist, including compressed `.xml.gz` guides.
  - **TiviMate-style program guide**: a top panel with the show's poster (from TMDB or the guide, otherwise the channel logo), the channel number, name and group, **LIVE**, the big title, day and time, time left, episode and category, progress, description and a preview of the channel with sound. Below, each channel with its number, logo and name, the shows with their times, a red line for the current time and a red outline on the channel that's playing. **Left** opens the group list as a side panel like the channel list (**Favorites**, **Recently watched**, **All** and each group with how many channels it has), and **Left** again opens the regular side menu.
  - **Watching a channel**: the bar at the bottom shows the channel, **LIVE**, video and audio format, the current show with its progress, start and end time, and what's on next. **Up and Down change the channel**, **OK** shows the channel bar and **OK** again opens the channel list over the video with what's on now (Left inside it opens the groups), **Instant Replay** goes back to the previous channel and Back goes to the guide.
  - **Smoother playback**: if a channel drops or freezes it reconnects by itself, and if it still fails it moves to the channel's next option. The audio track and subtitles you pick are remembered for each channel.
  - **Channel options**: when a playlist has the same channel several times (same `tvg-id`), it shows up once in the guide with one guide entry. While watching it, **Left and Right switch between its options**, and if one doesn't play the next one is tried. The preview in the guide always uses the first option.
  - Playlists work with any address, even without a `.m3u` ending or from a GitHub link.
  - **Guide (EPG)** section in **Settings → Live TV** and on the phone page: it shows which guide each playlist is using (its own or a custom one) and how many programs and channels loaded. You can set several guides for one playlist, separated by commas.
  - **Favorites**: press `*` on a channel to add or remove it. They show up first in the guide.
  - **Favorite channels** and **Recent channels** rows on the home, with what's on now, its progress, the time left and what's next. Press `*` on one to watch it, add it to or remove it from favorites, or remove it from recent channels.
  - **More Live TV settings** in **Settings → Live TV**: guide size (Compact, Normal, Large), show or hide channel numbers, logos, names, two-line names, show times, the current time line, the red outline and the preview; open on the last group; start on the last channel in full screen; reconnect automatically; switch to another option if one fails; remember audio and subtitles; reverse Up and Down; how long the channel bar stays; how often playlists and guides update; and shifting the guide's time when it's early or late.
  - **Program reminders**: in the guide, press **OK** on a program that hasn't started and choose **Remind me when it starts**. A bell shows on it, and a minute before it starts a card slides in from the top right with the channel logo, the program and the time, whatever you're watching in the app (a channel, a movie or a series). Press **OK** on it again to remove the reminder.
  - **Movie and series images**: the poster of each program is looked up on TMDB by its title (also when the guide shortens the name, like "A Bug's Life" for a longer title), so movies and series show their poster in the guide and on the home. The guide's own image is only used when TMDB has nothing and it's a vertical image big enough to look sharp; otherwise the channel logo shows. Needs your TMDB key; it can be turned off in **Settings → Live TV**.
  - The home hero for a channel looks like the other items: **Live TV · group**, what's on now with the time left and what's next, and its description.
  - **Channel and group management**: press `*` on a channel to rename or hide it, and on a group (in the group list) to add it to **favorite groups** (they go first, with a star), hide it or **lock it with a PIN** set in **Settings → Live TV → PIN**. Hidden channels and groups can be shown again from Settings.
  - The update notice is the same as the regular edition.
- **Plex** in **Settings → Media servers**, next to Jellyfin and Emby, like in Nuvio TV. Link your account with a code at plex.tv/link and all your servers are added, with their movie and show libraries on the home and as sources when you play something.
- **Simkl** as the **Continue Watching** source, next to Nuvio, Trakt and MDBList, in **Settings → Tracking**.

### Fixed
- The trailer on the details page no longer starts while you keep moving around; it only plays once you stay still for a few seconds.
- Moving up and down the side menu (Home, Live, Search, Discover, Library, Settings) no longer stutters: it only redraws the two options that change instead of the whole menu on every press.
- Smoother movement through the home rows when you scroll fast.
- Logos on the expanded card load much faster, reusing the one already loaded on the home.
- Badges in the player and on the pause screen now sit in their own row under the episode line, like Nuvio TV on Android TV.
- The addon filters in the player's **Sources** panel no longer go outside the panel.
- Built-in subtitles get the style you picked in the subtitles menu, as far as the Roku allows.
- `.ts` links with several audio tracks: the channel waits longer for slow links before reading their audio tracks, and when it can't read them the audio menu says why. With **Load all audio tracks from the original link** the progress bar now moves to where you skip. Skipping ahead or resuming in the middle of these files no longer stays loading, and a new file no longer keeps the audio tracks of the previous one.
- IPTV edition: opening **Settings** while you're on **Live** stops the channel's sound, and the preview comes back when you close Settings.
- IPTV edition: the guide no longer stays on "Loading guide..." forever. The top right now shows what it's doing (downloading, opening or reading the guide, with a percentage), programs appear as soon as the first guide is ready, the previous guide stays visible while a new one loads, and if it takes more than 10 minutes it stops waiting and tells you to check the link.
- IPTV edition: the **LIVE** badge is sharp and no longer looks cut on the sides.
- IPTV edition: MP3 audio shows as **MP3** instead of **MPG123**.
- IPTV edition: big guides (like the epgshare01 ones) load much faster and completely. The channel skips the programs of channels you don't have without reading them, keeps the unpacked guide in the Roku's larger storage, waits up to 15 minutes per guide and shows how many MB it has downloaded. If a guide arrives cut, **Settings → Live TV** says so.
- IPTV edition: each playlist can use **two guides at once** (**Settings → Live TV → Guide (EPG)**, or the **Live TV** tab of the phone page), and you can choose to also keep the playlist's own guide. Each line shows how many programs and channels each guide loaded.
- Built-in subtitles now show up even when the Roku's captions are turned off: choosing one in the subtitles menu turns them on, and the choice is applied again once the video starts.
- `.ts` links with several audio tracks (like DeepFlix): when you skip ahead or resume, the picture no longer starts pixelated, it no longer shows an earlier part than the progress bar and it no longer stops after a while. The channel now reads the real timestamps at several points of the file, starts each jump on a real full frame (it reads the video itself instead of trusting the file's marks, which some files put on every frame, even when the next full frame is further ahead) and never sends the same part twice. If it stops anyway, it reconnects up to 3 times keeping all the audio tracks before trying another way to open the link.

## [0.1.7] - 2026-11-21

### Added
- **Cloud library**, like in Nuvio TV. If you have TorBox, Premiumize or Real-Debrid connected, open **Library → Cloud library** to browse what you already have in those accounts: filter by provider and type (torrents, Usenet, web downloads, files), search by name and refresh. Each item shows how many playable files it has, its status and size. Pick a file to play it; the channel remembers where you stopped in each file and plays the next file when one ends. You can turn it off in **Settings → Connected services**.
- **Real-Debrid** in **Settings → Connected services**. For now it's only used for the cloud library.
- **Ratings**, like in Nuvio TV. Pick where they're saved in **Settings → Tracking → Ratings** (Trakt, Simkl or MDBList). A **Rate** button shows up on each title's details page with your current rating, and Trakt and MDBList also let you rate episodes from the episode options.
- **MDBList** in **Settings → Tracking**, next to Trakt and Simkl, to connect your account for tracking.
- New **Continue Watching** options in **Settings → Layout**, like in Nuvio TV: what opens when you pick something (stream, details, or details only for upcoming), order (default, streaming style or a separate Upcoming row), episode thumbnails, blur unwatched next episodes, up next from the furthest episode you watched, and showing next episodes before they air. They sync with your Nuvio account.
- **Mark as watched** in the Continue Watching options menu.
- **New subtitles menu**, like in Nuvio TV: subtitles are grouped by language first, and inside each language you see every track with where it comes from (built-in, server, source or addon), plus Forced, SDH and format tags. Back or Left returns to the languages.
- **Subtitle sync** in the subtitles menu: move them earlier or later in 0.1 s or 0.5 s steps (also with ⏪/⏩ while the bar is open), or use **Sync line**: when you hear a line, pick it from the list and the channel lines it up for you. The adjustment is saved per title.
- **Subtitle style** inside the player, with a live preview while you change size, color, background, edge, bold and height.
- Subtitles that come with the source (addons) and from Jellyfin/Emby show up in the menu too.
- **.ts files you can move around in**, like in Nuvio on phones: when a direct `.ts` link lets the Roku ask for it in pieces, the channel reads its real length from the file itself, so the bar shows the right duration and you can rewind, fast-forward and resume. If the file has several audio tracks, **all of them show up in the audio menu** with their language, and switching keeps you at the same minute. Audio formats your Roku can't play (like DTS) are marked; picking one opens the original link so the Roku plays it.
- **Rate with stars**, like in Nuvio TV: 5 stars that fill in half steps (1 to 10), with your score in large numbers, where it syncs and **Remove rating** / **Save** buttons.
- **Sources inside the player** look like Nuvio TV: a side panel with filters by addon, each source as a card with its badges, and the one that's playing marked.
- **Badges of the playing source** (the image ones, like 4K, HDR or Atmos) show under the title on the player bar and on the pause screen.
- **More Like This source** in **Settings → Tracking** (TMDB, Trakt or Simkl), like in Nuvio TV.
- **Mark as watched / unwatched now also goes to Trakt, Simkl and MDBList** when you have them connected, not only to your Nuvio account.
- Catalogs that need a filter (like Cinemeta's "by year" or "last videos") now show up in **Discover**, which picks the first value for you and lets you change it; they still stay out of the home rows. Thanks to **@JoshRob297** for spotting this (PR #33).

### Fixed
- When autoplay starts the next episode, a "Player error" (Execution timeout) no longer pops up and stays stuck on screen. While sorting the sources by audio, the channel looked up your profile and settings again for every single source; with a big profile that took too long. Now they're looked up once and reused until something changes.
- If an error does happen while a video is playing, the channel no longer shows a popup over the player that can't be closed.
- Subtitle languages are recognized better: Brazil vs Portugal Portuguese, Latin American vs Spain Spanish, simplified vs traditional Chinese, and names written in different ways (pob, pt-BR, "Latino", "Castellano"…). Your preferred language picks the closest match first.
- SRT/VTT subtitles that start with a hidden mark, have lines out of order, or several lines at the same time now show correctly. If a file is broken, a message tells you instead of failing silently.
- When autoplay is on and a debrid source can't be prepared, the channel moves on to the next source instead of stopping.
- TorBox sources that TorBox lists under a different hash are now recognized as cached.
- Very large TMDB logos and backgrounds are requested at the size the Roku shows, so they don't run out of image memory.

- **Next up** in Continue Watching now plays exactly that episode from the beginning, instead of sometimes jumping to the one after it, halfway through.
- The episode name no longer shows up twice in Continue Watching and on the home hero.
- **Collections** now show all their lists, not only the first one.
- A trailer no longer keeps playing in the background if you leave right as it starts, and trailers keep working after that. On the details page, the trailer only starts when you stop moving around.
- On the details page, when the buttons don't fit in one line (with Rate turned on), the rest go to a second line under **Continue** instead of being cut off.
- The pause screen no longer covers the paused picture with the title's image: you see exactly where you stopped, with the logo, description and info on top.
- When you play from Continue Watching before the details finish loading, the pause screen now fills in the description and info as soon as they arrive.
- The logo on the loading and pause screens reuses the one already loaded on the home instead of downloading it again.
- Subtitles that come with a source are no longer missing when a title starts very fast from Continue Watching.
- **Very large** subtitles now show up (they used to disappear), the style preview no longer darkens the top of the picture, and the style also applies to the video's own built-in subtitles.
- If the video stays loading after a big jump forward or back, the channel reopens it right at that minute.
- If your Nuvio account briefly answers without data, your collections are kept instead of being erased.
- **Skip recap / Skip intro** shows up again when the first source fails and the channel moves to another one. The skip times found while switching were thrown away and never looked up again.
- Moving fast around the home and then jumping to the menu, Search, Settings or a collection no longer freezes for a few seconds. The home now updates the big picture and gets the next titles ready only once you stop on a title, instead of for every title you pass.

Thanks to **@BenedettiLucca** for the subtitle, debrid and TorBox improvements (PR #32) and to **@JoshRob297** for the Discover catalogs fix (PR #33).

## [0.1.6] - 2026-11-16

### Added
- **Settings → About → Animated images (GIF)** shows how the last GIF loaded: how many of its frames arrived and through which route. If GIFs don't move on your Roku, this line helps find out why.

### Fixed
- The channel no longer freezes or closes after syncing an account with lots of settings, and the home moves more smoothly for everyone. The channel kept re-reading your saved settings from storage every time it needed one, many times per second while you moved around the home; with a big profile that got slow enough for the Roku to close the channel. Now it reads them once and only reads again when something changes.
- Collection GIFs work on every Roku again. Some Rokus downloaded the GIF and played it but never drew it, so the card only showed the cover image or looked see-through. Now the channel gets the GIF's frames as regular images and shows them one after another (up to 30 frames, then it loops).
- Posters on the home no longer turn gray when you scroll down and come back. Since 0.1.5, the backgrounds and logos the channel got ahead of time were kept in the Roku's image memory, which pushed out the posters and left no room for GIFs. Now they're saved to the Roku's storage instead, so they still load fast without using that memory. The hero logo also loads at the size it's shown.

## [0.1.5] - 2026-11-14

### Changed
- **Stereo audio only (2.0)** now sorts sources in four groups: first the ones that say they're stereo (2.0, stereo, AAC 2.0, DD 2.0), then the ones that don't say what audio they have, then the ones with both a 5.1 and a 2.0 track, and last the 5.1/7.1/Atmos ones. Auto-play picks from the first group that has something. "DD 2.0" and similar now count as stereo.

### Fixed
- Collection GIFs play again. In 0.1.4 they stayed black on Rokus that could play them before. While a GIF plays, the card's picture underneath is hidden so no white edge shows around it.
- With many profiles, the "Who's watching?" screen no longer cuts off profiles at the edges: the circles get a bit smaller so they all fit.
- The home loads titles faster as you move: the channel now gets the background, logo and details of the titles next to the one you're on ahead of time, so they're usually ready when you get there. TMDB backgrounds and logos load in the size the Roku actually shows (same quality on screen), and the background no longer goes blank while the next one loads.

## [0.1.4] - 2026-11-11

### Added
- **Hide spoilers**, like Nuvio TV (**Settings → Layout → Series page → Hide spoilers**), off by default. On episodes you haven't watched yet, the picture is blurred and the description is hidden. Episodes you've watched or started look normal.
- **Shuffle** button on series pages, like Nuvio TV. It plays a random episode that's already out (specials aren't included). You can hide it in **Settings → Layout → Series page → Shuffle button**.
- **Episode ratings** in the season list: each episode shows its rating with a star next to the date. The ratings come from the addon (IMDb) or from TMDB when the addon doesn't have them, and the full-screen episode view (`*`) says which one.

### Changed
- **Stereo audio only (2.0)** now reads only the source's name, description and file name (not the link), so a link that happens to contain "2.0" or similar no longer gets through. It also catches sources marked just "DD". Sources that list both a 5.1 and a 2.0 track go after the stereo ones and before the 5.1-only ones, and auto-play picks a stereo source whenever there is one.
- With **Stereo audio only (2.0)** turned on, sources marked 5.1, 7.1, Atmos, Dolby or DTS now move to the end of the source list instead of staying mixed with the rest, so stereo sources show up first. They aren't hidden, so you can still pick them. With **Skip audio your Roku can't play** on, sources with an audio format your Roku can't play also move to the end.
- When a source gets its own badge images from an addon or your Nuvio account, the channel's built-in badges (quality, codec, size) are hidden for that source.

### Fixed
- The channel opens again on Roku models that can't show animated images (like some older Roku TVs). Since 0.1.3 it closed right after the splash screen on those models. On them, collection GIFs just show the regular picture.
- Source badges no longer pile up on top of each other when a source has many of them.
- Collection GIFs no longer show a white edge or square corners around them.
- The trailer preview inside the expanded landscape card no longer shows square corners outside the frame.

## [0.1.3] - 2026-11-10

### Added
- **Remember last profile** (**Settings → Profiles → Remember last profile**), off by default. When the channel opens, it goes straight into the last profile you used instead of showing the profile list. If that profile has a PIN, it still asks for it.
- **Audio your Roku can play** (**Settings → Playback → Your Roku's audio**). The channel checks which audio formats your Roku (and the TV or soundbar connected to it) can play: stereo, 5.1, Dolby Digital, Dolby Digital Plus, DTS and TrueHD, and shows what it supports and what it doesn't. With **Skip audio your Roku can't play** (on by default), auto-play and **If a source fails** skip sources whose name says they use an audio format from the No list, and then apply your regex to the ones left. **Stereo audio only (2.0)**, off by default, skips sources marked 5.1, 7.1, Atmos, Dolby or DTS unless they also say 2.0 or stereo.

### Fixed
- **See all** in the Grid home no longer closes the channel. It now opens the whole catalog from the addon, like Nuvio TV, instead of only the titles shown on the home.
- **Trakt lists** in collections no longer fail with 403. Some list numbers came from your Nuvio account in a format the Roku rounded, so the channel asked Trakt for a list that didn't exist. It now reads the exact number.
- **Sync now** no longer fails with "Your Nuvio account has no profiles". If your Nuvio account doesn't have profiles yet, the channel now syncs using your current profile, so Continue Watching and the rest of your data stay linked to it.
- Animated images (GIFs) on collection cards now play in every home style, not only in Grid. They sit right on the focused card with rounded corners.
- Title details open faster again. Trakt comments now load after the details are on screen, and they are translated to the channel language again, with a backup translator when the first one doesn't answer.
- Posters no longer show dark square corners over backdrops on Roku devices with an HD screen layout.
- The **modern sidebar** now goes all the way down the screen with the options centered, like in Nuvio TV.

## [0.1.2] - 2026-11-07

### Added
- **Home styles like Nuvio TV** (**Settings → Layout → Home style**): **Modern** (the hero stays fixed at the top with one active row, like before), **Classic** (a hero at the top that changes by itself between titles from your catalogs, and the rows scroll down below it) and **Grid** (each catalog in several rows of posters, with a **See all** tile that opens the whole catalog as a grid). Your Nuvio account's home style syncs too.
- **More home layout options from Nuvio TV** in **Settings → Layout**: full-screen hero backdrop (Modern), backdrop of the focused title on the right side (Classic), show or hide the hero and choose which catalogs it uses (Classic and Grid), titles under posters, hide movies and shows that haven't been released yet, and show or hide the IMDb rating on the home hero. They sync with your Nuvio account.
- **Sidebar options like Nuvio TV** (**Settings → Layout → Sidebar**): the **modern sidebar** is a floating panel that opens when you go left, with a small pill at the top left that shows where you are. You can make it translucent (Roku can't blur, so it looks semi-transparent) or hide the pill. With the regular sidebar you can collapse it so it only shows up when you go left.
- **Create your own accent color**, like Nuvio TV's custom theme. **Settings → Appearance → Accent color** now shows each color with a preview, and **Create a color** lets you pick from more colors or type any color code (for example FF5CA8). You can also pick it with the color picker on the phone page. A custom color from your Nuvio account now shows up as is, and a custom color you make on the Roku is sent to your account.
- **Ambient mode like Nuvio TV** (**Settings → Appearance → Ambient mode**), off by default. If you don't touch the remote for a while on the home, library, search or Discover screens, it shows full-screen backdrops from your first catalogs, slowly moving, with the logo or title and genres. Any button closes it and you're right where you left off. You choose when it starts (1 to 30 minutes). Your Roku's own screensaver can still appear first if its time is shorter. If you set it in your Nuvio account, it syncs too.

### Fixed
- **TorBox**: some cached torrents failed with "torrent_id: Input should be a valid integer". The channel now reads TorBox's torrent and file numbers exactly as TorBox sends them, even very large ones, so it always sends a valid number.

## [0.1.1] - 2026-11-05

### Added
- **Loading screen like Nuvio TV**: when you press Play, the title's background and logo show up right away while the channel finds and chooses the source, instead of the "Finding links" box. Under the logo it says what's happening (finding sources, choosing one, checking the link, loading, trying another way to open it). If you prefer only the background and logo, turn off **Settings → Playback → Loading screen → Show what's happening**.
- **Try another source when one fails** (**Settings → Playback → If a source fails**), off by default. When a source doesn't open, the channel picks another compatible one from the results, following your auto-play rules (regex or first source) and never repeating one that already failed, all while the loading screen stays up. You choose how many sources it can try (1 to 5). After that it shows you the list so you can pick one yourself.

### Changed
- When a Trakt list in a collection fails, the message also shows the list number the channel asked Trakt for.

### Fixed
- Cached torrents with **TorBox** could fail with "TorBox could not prepare this link". The channel now asks TorBox for the link the same way Nuvio TV does, waits a moment when TorBox isn't ready yet, and if it still fails the message says what TorBox answered and at which step.
- **TorBox**: some cached torrents failed with "(step 2 · 422)". When TorBox doesn't accept the torrent number, the channel now finds the torrent in your TorBox list instead, and the message shows exactly what TorBox rejected.

## [0.1.0] - 2026-11-03

### Added
- **Change how it opens** button in the player, next to Sources, works like Nuvio's switch player button. Each link can be opened in several ways (automatic, HLS, MKV, MP4, cleaned on the Roku...). If a video doesn't load, gets stuck or has no sound, press it to try the next way. Each press moves to the next one, keeps your place, and shows which way you're on.
- **Trakt and MDBList as sources**, like Nuvio TV: in **Settings → Tracking → Sources**, choose where **Continue Watching** comes from (Nuvio, Trakt or MDBList) and where your **library** comes from (My List, Trakt or MDBList). With Trakt or MDBList, Continue Watching shows what you left halfway there and your next episodes, the library shows your watchlist and your personal lists, and adding or removing from My List also changes your watchlist on that service.
- **Trakt comments** on the details page, in a new **Comments** tab next to Cast and More like this. Comments in another language are translated into the channel's language, and you can still see the original. Comments with spoilers stay hidden until you press OK. You can turn comments or their translation off in **Settings → Tracking**.
- What you watch is now also registered in **MDBList** (start, pause and end) when your MDBList account is connected, like it already was with Trakt and Simkl.

### Fixed
- When you pressed `*` to choose a source, sometimes the list didn't show which source or filter was selected, even though you could move through it. The highlight now always shows.
- Trakt lists in collections that failed with "Trakt (403)" now try again the same way Nuvio TV asks Trakt for them, and if they still fail the message says why.

## [0.0.9] - 2026-11-01

### Added
- **Connected services** (TorBox and Premiumize), like Nuvio TV: in **Settings → Connected services**, link your TorBox account with a QR code or enter your TorBox or Premiumize API key. They also come in from your Nuvio account. Torrent results from your addons that are already cached on your service now show up as sources (with a TB or PM badge) and play directly. Torrents that aren't cached are still skipped.
- **Media servers** (Jellyfin and Emby), like Nuvio TV: in **Settings → Media servers**, sign in with your server address, username and password. Your movie and series libraries show up as rows on the home screen, and when a title is on your server it appears first in the sources, as the original file or converted by the server (HLS) for files your Roku can't play. You can turn the server off, choose which libraries to show, refresh them or remove the server.

### Changed
- On the details page, you can now select a production company or network to see its movies and series, like Nuvio TV.

### Fixed
- Pressing Back while watching could sometimes show the error "'Dot' Operator attempted with invalid BrightScript Component" and leave you stuck in the video. The video now always closes and takes you back to the previous screen.
- Some videos played without sound, and the player showed only one audio track even when the file had more. This happened with links that don't end in `.mkv` or `.mp4` (like many AIOStreams, TorBox and other debrid links). The channel now checks what kind of file it is and tells the Roku, so all audio tracks show up.
- The posters in More like this and the collection showed dark square corners around the rounded edges.
- In Discover, the highlight was slow to move, so sometimes two posters looked selected at once. Also, when you opened Discover a poster looked selected even though you were on the filters at the top.
- When the first way of opening a link fails and another way works, the channel remembers it for that site, so next time it opens right away.
- In the player's Episodes panel, the video showed through the corners of the episode pictures, and the Up next card could do the same.

## [0.0.8] - 2026-10-31

### Added
- **Episode options**, like Nuvio TV: on the details page, press `*` on an episode to see it full screen with its picture, rating and description, and mark it as watched or unwatched, mark the whole season, mark the previous episodes of the season, play it, play it manually or start it from the beginning. Use left and right to move between episodes. Changes are sent to your Nuvio account.
- **Profile PIN**: profiles locked with a PIN in your Nuvio account now ask for the 4-digit PIN on the Roku before opening, and show a lock on the profile screen. The PIN is checked by your Nuvio account. To set, change or remove a PIN, use Nuvio on another device.
- **Episodes panel in the player**, like Nuvio TV: the Episodes button opens a side panel over the video with the seasons and episodes, with pictures and descriptions, instead of closing the video.
- **More like this, collection and production** on the details page, like Nuvio TV: below the episodes there are tabs for Cast, More like this and the movie's collection (for example, every movie of a saga), and the production companies or networks are shown at the end. They need a TMDB key.

### Changed
- **Recommendations at the end of a movie** Full screen with the backdrop, logo, rating, year and description, while the movie keeps playing in a small window. They change on their own every 10 seconds, and you can also move between them.
- **Discover** now moves the highlight across the grid instead of sliding the whole row, like Nuvio TV.
- When a video gets stuck loading, the channel shows the title's backdrop and logo with the loading percentage, like Nuvio, instead of a black screen.
- TMDB now only works with a TMDB key from your Nuvio account or one you add yourself. Its language follows the channel's language unless you choose another one in **Settings → Integrations → Metadata language**.

### Fixed
- YouTube trailers in your language weren't playing, so the channel fell back to the English trailer from IMDb. The channel now opens YouTube the same way Nuvio TV on Android does, trying several YouTube clients and refreshing its session when YouTube asks for it. **Settings → About** shows what happened with the last YouTube trailer.
- Some sources played without sound because the channel picked an audio track the Roku can't play (like DTS or TrueHD). It now skips those tracks and picks one the Roku can play.
- **Next up** wasn't showing at the top of Continue Watching. The channel now builds it from your watched episodes, like Nuvio, and refreshes your Continue Watching from your Nuvio account every few minutes and after you stop watching.
- Watching more than 95% of a movie or episode now marks it as watched and sends it to your Nuvio account.
- After reloading sources, the arrows sometimes stopped responding until you pressed them many times.
- After watching something, some posters on the home screen could stay gray. They now load again.
- Cast photos took very long or never loaded on some Rokus. They now load straight from TMDB.

## [0.0.7] - 2026-10-27

### Added
- New auto-play preset **HDR without Dolby Vision**, for TVs with HDR but no Dolby Vision.
- If your TV doesn't support Dolby Vision, auto-play skips sources that are only Dolby Vision (they show a green or purple picture). Sources marked DV + HDR10 still play. **Settings → About** shows whether your TV supports Dolby Vision.
- **Settings → About** shows your Roku model and video mode, and which formats it supports (HEVC, HDR10, Dolby Vision and 4K).

### Fixed
- Addons whose link has something after `manifest.json` (like `manifest.json?token=...`) showed their catalogs but never returned sources. The channel now keeps that part at the end of every request, like Nuvio on Android and phones. These links can also be added from the phone page now.
- With a light theme color (like Nuvio's White theme), the selected player buttons, source filters and switches turned completely white and their icons disappeared. Icons and text on the highlight now turn dark when the color is light.
- Shows with many seasons couldn't scroll past the seasons that fit on screen. The season tabs now scroll with the focus.
- Single `.ts` video files stayed frozen at 0:00 with a huge length (around 10 hours). The channel now checks what the link really is before playing it, and plays these files through a small playlist made on the Roku, so they can play and seek.
- If a source never starts playing, the channel now tries the next way to open it after 20 seconds, and shows an error at the end instead of staying frozen.

## [0.0.6] - 2026-10-26

### Added
- **Discover**, like Nuvio TV: browse any catalog from your addons by type, catalog and genre, and more titles load as you scroll down. By default it's a button under the keyboard in Search. In **Settings → Layout → Discover location** you can move it to its own spot in the side menu or turn it off. This setting syncs with your Nuvio account.
- **Recent searches** in Search, like Nuvio TV. Your last 8 searches show up when the search box is empty. Select one to search again, use the X next to it to remove it, or use **Clear history**. Each profile has its own history.
- **MDBList account**, like Nuvio: in **Settings → Integrations → MDBList account**, scan the QR code with your phone and approve. Ratings and MDBList lists then work with your account, without typing a key.

### Changed
- The trailer that plays on the home screen after a few seconds on a title now fills the whole screen, like Nuvio TV on Android. The rows, the side menu and the description fade out and only the title logo stays. Press any button to stop it and go back to the rows.

### Fixed
- MDBList ratings were downloaded but never shown. They now appear on the details page under the title info, with each site's icon, like Nuvio.
- The MDBList key from your Nuvio account (and the MDBList account) was saved but read back as empty, so the channel always said it was missing. This could also affect other settings synced from your account.

## [0.0.5] - 2026-10-25

### Added
- Interface in French, German, Italian, Dutch, Polish, Turkish, Romanian, Czech and Hungarian. Choose it in **Settings → Appearance → Interface language**, or leave it on Automatic to use your Roku's language. The texts reuse the Nuvio TV translations wherever the wording is the same.
- New version notice, like Nuvio on Smart TVs. When a new release is out on GitHub, the channel shows what's new once, with a small QR code to download it. The notes appear in Spanish or English depending on your Roku, and other languages get an automatic translation.

### Changed
- The home screen shows up sooner, especially the first time or after reinstalling the channel. If one catalog is slow, the rest appear after a few seconds instead of waiting for it, and the slow one is added when it arrives.
- Titles in other alphabets (like Japanese or Chinese) are translated after the rows appear, so they no longer hold up the whole home screen.
- With a language other than Spanish or Portuguese, the phone setup page opens in English.

### Fixed
- Catalogs that answered while the channel was busy could be marked as "took too long" and stay empty.
- The movie length on the details page said "min left" in English.

## [0.0.4] - 2026-10-25

### Added
- Skip intro, recap and credits. A **Skip** button appears during those parts, and each one can also be skipped automatically (**Settings → Playback → Skip segments**). Uses introdb.app, and AniSkip for anime.
- Next episode card near the end of an episode, with a countdown when auto-play is on. It appears when the credits start if they are known, or at the percentage or minutes before the end that you choose.
- Preload the next episode's sources before the card appears.
- Option to use the first available source when the next episode doesn't have the same source group, or to show the list instead.
- **Are you still watching?** on the full screen after several episodes in a row, with Yes and No.
- Recommendations near the end of a movie or the last episode (needs TMDB). Select one to open its details.
- Content warnings (nudity, violence, profanity, drugs and frightening scenes) for a few seconds when a title starts.
- Hide SDH subtitles and show only your preferred subtitle languages.
- Subtitle style for addon subtitles: size, color, background, edge, bold and height. Subtitles inside the video keep the Roku style from **Settings → Accessibility → Captions style**.
- Playback stats overlay with resolution, codec, audio and bitrate (**Settings → Advanced**).
- All these settings sync with your Nuvio account.
- **Next up** in Continue Watching: when you finish an episode, the next one appears in the row so you can keep going.

### Fixed
- Settings from your Nuvio TV account now really come to the Roku (trailer on idle, custom poster, regex, secondary audio language, reuse last link and the rest). Nuvio stores each value with its type, and the Roku was ignoring them. Changes made on the Roku are also sent back in the format Nuvio TV reads. Subtitle style, addon name and type suffix on catalogs are also synced now.
- Posters, episodes, cast photos and profile pictures rounded on one side only on HD Rokus. If it still happens, **Settings → Advanced → Rounded corners** has other options.
- The channel no longer freezes when you switch to another profile.
- Search no longer turns the focused poster into a wide card after a few seconds.
- If something fails inside the player, the channel shows the error instead of closing.
- You can type your TMDB and MDBList keys on the TV in **Settings → Integrations**, and saving keys from the phone page no longer fails with "Couldn't connect to the Roku".
- One more way to open .ts links on Rokus that couldn't play them.
- Posters and the wide focused card no longer show square corners outside the focus frame on HD Rokus.
- The title logo at the top of the home screen loads faster and only once, in your language. The channel asks TMDB only for the logo first, without waiting for the rest of the details, and remembers logos it already found.
- The MDBList key comes from the Nuvio profile you're using. Before, the sync went through all your profiles and the last one, without a key, erased it. The channel also syncs again when you switch profiles. A key you typed on the TV or the phone page stays.
- Your TMDB key also comes from the Nuvio profile you're using, like the MDBList key. **Settings → Integrations** shows what the channel found in your account the last time it checked.
- Keys typed on the TV keyboard are read correctly on newer Roku OS versions, and every setting is also saved in the channel's files in case the Roku storage is full.
- Trailers prefer your TMDB region and try a second way to open YouTube trailers before falling back to English.
- The Roku keeps only small settings in its own storage, which has a 16 KB limit. Your library and Continue Watching filled it up, so new changes (like an MDBList key typed on the TV) weren't being saved. They now live in the channel's files.
- Home rows update in place when catalogs finish loading, instead of disappearing and loading again.
- The channel icon and splash screen have the right size on HD Rokus.
- A key you type on the TV is no longer replaced by your Nuvio account sync.
- Auto-play checks what your Roku can play and never picks sources it can't (HEVC / x265 on models without HEVC, 4K when the Roku or TV isn't in 4K), even when they match your regex. If none of the sources can play, it shows the list. When one of those fails, the error says why. You can turn this off in **Settings → Playback → Prefer Roku-compatible sources**.
- **Settings → About** shows the Roku model, video mode, whether it plays HEVC and the free storage space.
- Trakt lists in collections failed with "Trakt (403)" because the list number wasn't sent. TMDB collections, companies, networks and people saved with a numeric ID also loaded the wrong titles. Both now work, and Trakt lists in a folder load at the same time instead of one by one.
- The channel saved home posters in the background while you browsed, which slowed down everything else (collections, cast photos) and sometimes made posters stop loading. It now waits until the home screen is ready, downloads less at once and stops as soon as you open something.
- Playing a source again after leaving it no longer fails with "the connection dropped". If the link can't resume where you left off, the channel tries again with another method, and if that fails too it starts from the beginning instead of showing an error.

- The channel no longer freezes when you go back to the home screen after opening Settings.
- IPTV and other links without a file extension play again. Since 0.0.3 the channel gave the Roku a list of formats to try, and the Roku rejected it, so the screen stayed black until "the connection dropped". The Roku now detects the format by itself first, like in 0.0.2.

### Changed
- The README explains which codecs some Roku models can't play.
- The README explains how to keep the Roku in 4K with **Settings → Display type → Auto detect**.
- The README and this changelog are also available in Spanish.

### Known issues
- The MDBList key from your Nuvio account still doesn't reach the Roku for some accounts. **Settings → Integrations** shows what the channel found in your account, to help find the cause.

## [0.0.3] - 2026-10-24

### Added
- Nuvio sign-in screen the first time you open the channel, with a QR code like the other Nuvio apps. You can also continue without an account and add addons from your phone or from Settings on the TV.
- Portuguese interface and phone setup page. Choose it in **Settings → Appearance → Interface language**.
- Press `*` on Continue Watching for the Nuvio TV options: go to details, play manually, start from the beginning or remove it. Removed items are also removed from your Nuvio account.
- Press `*` on any poster to go to details, add it to or remove it from your library, or mark it as watched or unwatched. Watched titles show a check mark, synced with Nuvio.
- Details page like Nuvio: season tabs, episode cards with description, date, length and preview image in your metadata language, cast with photos and the director or creators.
- Nuvio-style Settings, account QR, Trakt and Simkl codes, Watch Party panel and join screen.
- Your active Nuvio collections are listed in **Settings → Content and discovery**, where you can turn each one on or off.
- Collection folders with TMDB (lists, collections, people, companies, networks and discover) and Trakt list sources, not only addon catalogs.
- All TMDB languages from Nuvio TV, and full language lists for audio and subtitles.
- **Prefer Roku-compatible sources** in Settings → Playback: auto-play leaves REMUX files with TrueHD or DTS-HD audio, and 4K when your TV is not in 4K mode, for last.
- The player lists every audio track the Roku reports, even repeated languages, with the track name and format.
- Addon subtitles that arrive after playback starts can be picked from the subtitles menu.
- Version shown on the Roku as 0.0.3 beta.
- Select an actor on the details page to see their movies and series (needs TMDB).
- Press `*` on the Play button of the details page to choose the source manually.
- Loading screen like Nuvio while a source opens: the title's backdrop with its logo in the middle.
- Source list like Nuvio: a refresh button and one filter per addon that you can select, scrolling sideways when there are many.
- Collection folders show their GIF while focused, like Nuvio (needs a Roku that supports animated images; GIFs are converted to animated WebP), and their title logo and hero video in the home banner.
- When a collection folder can't load a source, the channel says which one and why (for example a Trakt error code or an addon that isn't installed).
- Titles in Chinese, Japanese, Korean and other scripts the Roku can't draw are shown with their TMDB name in your metadata language, or in English.
- On Xtream live channels that play through HLS with a single audio track, the audio menu offers to load all audio tracks from the original `.ts` link. If the Roku can't open it, it goes back to the version that works.
- The interface language is chosen from a list, and the notice to reopen the channel is shown in the language you picked.

### Changed
- Home opens right away with the last loaded rows and refreshes them in the background, and catalogs are loaded in parallel. The "addons loaded" messages are gone.
- Continue Watching plays directly with the last source you used instead of opening the details page. If that link expired, it looks for sources again.
- Option menus, audio, subtitle and source menus use the Nuvio TV dialog style.
- Posters and cards have rounder corners, matching Nuvio, and the focus border follows them.
- Trailers look for a trailer in your metadata language first.
- Only the settings you change on the Roku, and that already exist in your Nuvio account, are sent to your account. Home catalogs that only exist on the Roku are no longer added to your account.
- Continue Watching from your account shows one entry per show (the latest episode) and keeps local progress that hasn't been sent yet.
- Collection tiles only show the folder name when the collection says so.
- The library no longer shows Continue Watching, and its posters don't expand or play trailers.
- The focused source is only highlighted, without the outer border, and the highlight moves with the list instead of appearing late.
- Emojis are removed from every title, name and description, not only in sources.
- Round images, icons, switches and player buttons are drawn at their exact size, so they look sharper.
- Home posters are saved on the Roku after they load, so they don't load again when you scroll back.

### Fixed
- Watch Party ended when you paused, and other devices didn't follow the Roku. The Roku now sends its state to the room right away and only leaves when the room really ends.
- Resuming from Continue Watching started from the beginning on some sources.
- Seeking far ahead jumped back to the old position.
- Some sources closed the player without an error, and Continue Watching progress could disappear because of it. The channel now retries the link in other formats before showing an error.
- Changing the audio track sometimes reverted to the original track.
- Switching sources from the player sometimes did nothing or closed the player.
- Subtitles from addons only loaded sometimes.
- Xtream IPTV live channels (`.ts`) didn't play. The channel now tries the HLS version of the link.
- Movie logos didn't show on the player and pause screen when a title was played again.
- Adding a title to My List from a landscape row saved the landscape image instead of the poster.
- Collections showed the folder name over the cover even when it was hidden in the collection.
- The MDBList key was not brought from your Nuvio account on some profiles.
- The Trakt and MDBList cards on the phone setup page were broken.
- Only the first source in the list could be selected with OK.
- `*` on Continue Watching opened Settings.
- After opening the audio, subtitles or sources menu in the player, the remote stopped responding until the channel was closed.
- Home catalogs that took too long disappeared a few seconds after loading. They now keep their last loaded titles.
- The focus border on posters, cards and episodes was cut at the top and its corners didn't match. It now sits inside the card.
- Trailers and backdrops in the expanded card had square corners.
- The focus border in the source list appeared late and could stay on several sources at once. The last source was cut off.
- On/off switches and buttons looked cut at the edges.
- Emojis in collection and catalog names showed as empty boxes.
- My List saved the landscape image for a moment before switching to the poster.
- Live channels appeared in Continue Watching.
- Back on the profile screen opened from the app returns to your profile instead of closing the channel.
- The channel froze after removing the last title from My List.
- Saving the TMDB or MDBList key from the phone page sometimes said it couldn't connect to the Roku.
- Collection folders with list ids stored as decimal numbers didn't load.
- Collection logos and images linked from GitHub pages (`github.com/.../blob/...?raw=true`) didn't show.
- TMDB collection sources with a maximum rating of 0 returned no titles.
- The About section still said version 2.2.0.
- Trakt lists in collections now retry with your Trakt account and with both movies and shows when the first request comes back empty.


## [0.0.2] - 2026-10-21

### Added
- Two-way Nuvio sync. The channel syncs with your Nuvio account every time it opens, and changes made on the Roku are sent back a few seconds later: addons, My List, Continue Watching progress, settings and home catalog order. Only the settings you change on the Roku are updated in your account.
- Addons are read from your account's addon list for each profile, like Nuvio TV for Smart TVs.
- Home catalog order, hidden catalogs and custom catalog names from your Nuvio account.
- Nuvio collections on the home screen, in the same place as in Nuvio. Opening a folder shows its catalogs.
- Profile pictures from your Nuvio account, on the profile screen and the side menu.
- Your Nuvio theme color is used as the channel accent color.
- Trailer for the focused poster, played in the home hero or in the expanded card, like Nuvio.
- Trakt, Simkl and TMDB work without creating your own apps or keys. You only need to link your Trakt or Simkl account.
- Continue Watching cards like Nuvio: time left badge, episode number, title, episode name and a thin progress bar. Focusing one shows the episode, genre, year and time left at the top.
- Landscape and square catalogs keep their shape instead of being shown as posters.
- Flag emojis in source descriptions are shown as the language name (for example Latino, Castellano or English).
- Skipping in the player speeds up the longer you hold or keep pressing left and right: 10 seconds, then 30 seconds, 1 minute and 2 minutes.

### Changed
- The expanded poster now looks like Nuvio (backdrop with only the logo or title), and the posters after it move to the right instead of being covered.
- Rows keep the focused title on the left edge, like Nuvio.
- The focus border uses your accent color and hugs posters and cards.
- The details page hides while its trailer plays. Any button brings it back.
- Trakt and Simkl no longer ask for a Client ID or Client Secret on the phone page.
- Clearer name and description for the profile color setting.
- The Settings side menu now fits every section.

### Fixed
- Settings did not open.
- Audio and subtitle tracks could not be changed in the player.
- The expanded poster appeared in the top left corner of the screen.
- Dark pixels around the expanded poster and behind poster corners.
- The progress bar stayed at the start on videos where the Roku doesn't report a length.
- The phone setup page could stop responding ("Could not reach the Roku"). It now shows the real error and restarts by itself.
- Emojis that Roku can't show appeared as empty boxes in source descriptions.
- The focus border was cut off on the left side of rows.
- Some checks with missing values could stop the channel on real Roku devices.

## [0.0.1] - 2026-10-21

First public release (first beta).

### Added
- English interface, alongside Spanish. Choose it in **Settings → Appearance → Interface language** (Automatic follows your Roku's language). The phone setup page follows the same language.
- Nuvio-style source list: addon filter chips, full addon formatter text, addon logo and resume or start-over chip.
- Built-in source badges for quality, HDR / Dolby Vision, codec, audio and file size.
- Fusion badges, imported from your Nuvio account or from a badge JSON URL on the phone page, shown at the top or bottom of each source.
- Auto-play modes: Manual, First source and Regex match. They use the same regex rules as Nuvio TV, including presets, allowed addons and selection timeout.
- Reuse last link, same source for the next episode and remember each show's source.
- Preferred and secondary audio languages (System, Original or a specific language).
- Preferred and secondary subtitle languages, plus forced subtitles.
- Custom poster URL patterns with Nuvio placeholders (`{id}`, `{imdb_id}`, `{tmdb_id}`, `{type}` and more). The channel falls back to the original poster if the custom one fails to load.
- Focused poster that expands into a landscape card after a delay, with an optional muted trailer.
- Trailers: a trailer button on the details page and optional auto-play. Sources are IMDb first, then the title's own trailers, then YouTube.
- Nuvio account sync for player, auto-play, layout, trailer, TMDB, MDBList and badge settings, plus your MDBList API key.
- **Fuentes** and **Tráilers** sections in Settings.
- Phone page options for the auto-play regex, custom poster pattern, Fusion badges and switching back to the official server.

### Changed
- The Nuvio server address lives in `components/Config.brs`. It is empty in the source code, like the official Nuvio repositories, and filled in the release builds.

### Fixed
- Synced settings with mixed-case names that were sometimes not applied.

## Internal builds before 0.0.1

### 2026-10-20

#### Added
- Nuvio account sign-in with QR or email, which pulls profiles, addons, library, Continue Watching and settings.
- TMDB metadata in your language and MDBList ratings.
- Trakt and Simkl scrobbling.
- Preferred audio and subtitle languages.
- Continue Watching in landscape with episode images, configurable to poster.
- Profile picker with a black background tinted by the profile color.
- Nuvio-style Settings screen.

#### Changed
- The pause screen now waits longer before it appears.

#### Fixed
- Subtitle and audio track detection in the player.
- Switching sources while something was already playing.
- The last home row being cut off.

### 2026-10

#### Added
- Rebuilt channel with a Nuvio-style interface: side navigation rail, home hero, details page, episodes view, custom player and pause screen.
- Stremio-style addons for catalogs, metadata, streams and subtitles.
- Search across all addons.
- Profiles, My List and Continue Watching.
- Phone setup page to add addons, import collections and manage catalogs and profiles.
- Real Nuvio logos and branding (unofficial fork, used with permission).

#### Fixed
- Remote controls and settings that didn't respond.
- The phone page doing nothing when sending addons.
- Empty catalogs.
- Missing sources for titles from TMDB-based catalogs.
