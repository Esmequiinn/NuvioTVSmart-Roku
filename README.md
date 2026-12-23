# Nuvio TV for Roku

**English** · [Español](README.es.md)

<div align="center">

  <img src="assets/brand/app_logo_wordmark.png" alt="Nuvio" width="300" />

  <p>
    A free, open-source media app for your phone, your desktop, and the TV you already own.
    <br />
    Bring your own sources. Nuvio turns them into a library with artwork, ratings, subtitles, and your place saved on every screen.
  </p>

  [Website](https://nuvio.tv) · [GitHub releases](https://github.com/NuvioMedia/NuvioTVSmart/releases/latest) · [Support Nuvio](https://nuvio.tv/support)

</div>

This is an unofficial Roku channel based on [Nuvio](https://github.com/NuvioMedia). It is in **beta**: the current version is **0.2.2**. It lets you browse and play content from Stremio-style addons on any Roku TV or streaming stick.

**Nuvio TV is on the [Roku Channel Store](https://channelstore.roku.com/details/ecc53316c7c9f9a329cd5c50a61d9e13:037650bde6a51ccb99e22852d4b0b62e/nuvio-tv).** You can also find it by searching "Nuvio TV" in the Streaming Store on your Roku.

> **This is not an official Nuvio app** and it is not affiliated with or endorsed by the Nuvio team. It does not host, store or distribute any content. Everything you see comes from the addons you install.

> **AI was madly used on this, so any thoughts you have about that, keep them to yourself I just wanted to have nuvio on my sh!ty Roku.**

---

## Features

- Stremio-style addons: catalogs, metadata, streams and subtitles
- Nuvio-style interface: side navigation rail, home hero, profile picker, details page, episodes view and pause screen
- Custom player with source switching, audio tracks and subtitles
- Skip intro, recap and credits (introdb.app, and AniSkip for anime), with optional auto-skip
- Next episode card with countdown, next episode preloading and **Are you still watching?** on the full screen
- Recommendations at the end of a movie and content warnings when a title starts
- Subtitle style for addon subtitles, SDH filtering and preferred-languages-only subtitles
- Playback stats overlay
- **Next up** in Continue Watching after you finish an episode
- Search across all your addons, with recent searches
- Discover: browse any addon catalog by type, catalog and genre, from Search or its own spot in the side menu
- Profiles, with shared or per-profile addons
- My List and Continue Watching
- Phone setup page: add addons, create, edit and import collections, manage catalogs and settings from your phone's browser
- Nuvio-style sign-in screen the first time you open the channel, or continue without an account and add addons from your phone or the TV
- Nuvio account sign-in (QR or email) with two-way sync of profiles, addons, library, progress, settings and home catalogs
- Nuvio collections (addon, TMDB and Trakt sources), profile pictures and theme color from your account
- Watch Party with your Nuvio account
- Nuvio TV options with the `*` button: go to details, play manually, start from the beginning or remove from Continue Watching, and add to library or mark as watched on any poster
- Details page like Nuvio: episodes with descriptions and preview images in your metadata language, ratings, cast and crew
- TMDB metadata in your language and MDBList ratings
- Trakt and Simkl scrobbling, just link your account
- Works with debrid services through your addons (for example AIOStreams)
- Auto-play: first source, manual or regex match, compatible with your Nuvio TV regex patterns
- Nuvio-style source list with full formatter text, quality badges and Fusion badges
- Custom poster URL patterns (RPDB-style placeholders)
- Trailers from IMDb and YouTube, on the details page, the home hero or the expanded card
- Focused poster that expands into a landscape card
- Landscape and square catalogs
- Interface in Spanish, English, Portuguese, French, German, Italian, Dutch, Polish, Turkish, Romanian, Czech and Hungarian
- Fast home: the last home screen opens right away while catalogs refresh in the background
- New version notice with what's new and a QR code to download it
- Full-screen trailer on the home screen after a few seconds on a title, like Nuvio TV on Android
- Episode options with the `*` button on the details page, like Nuvio TV: mark an episode, its season or the previous ones as watched, play, play manually or start from the beginning
- Profiles locked with a PIN in your Nuvio account ask for the PIN on the Roku
- More like this, collection, and production companies or networks on the details page, like Nuvio TV
- Connected services like Nuvio TV: TorBox (QR or API key) and Premiumize (API key), to play torrent results that are already cached on your service
- Media servers like Nuvio TV: Jellyfin, Emby and Plex libraries on the home screen and as sources
- IPTV edition: M3U playlists and Xtream accounts per profile with a program guide, channel info bar, Up/Down to change channels, favorites and recently watched channels
- Ratings saved to Trakt, Simkl or MDBList, for titles and episodes
- Cloud library like Nuvio TV: browse and play what you already have in your TorBox, Premiumize or Real-Debrid account, with provider and type filters, search, resume and next file
- **Change how it opens** button in the player, like Nuvio's switch player button: try the next way of opening a link when it doesn't load or has no sound
- Trakt or MDBList as the source of Continue Watching and your library, with your watchlist and personal lists
- Trakt comments on the details page
- MDBList scrobbling
- Nuvio-style loading screen with the title's background and logo, and what's happening under it
- Optional: try another compatible source automatically when one fails
- Modern, Classic and Grid home styles like Nuvio TV, with a rotating hero, See all tiles and more layout options
- Modern sidebar like Nuvio TV, or a sidebar that only shows up when you need it
- Your own accent color, from more colors or any color code, like Nuvio TV's custom theme
- Ambient mode like Nuvio TV: full-screen backdrops from your catalogs when you leave the remote alone

## Status

Some features haven't been tried yet. If you test any of the **Not tested yet** items, please open an issue and tell us how it went.

| Feature | Status |
| --- | --- |
| HTTP stream addons (direct `http`/`https` links) | ✅ Working |
| Catalog addons | ✅ Working |
| Metadata addons | ✅ Working |
| Metadata language | ✅ Working |
| Source player (playback and switching sources) | ✅ Working |
| Search | ✅ Working |
| My List | ✅ Working |
| Home hero | ✅ Working |
| Side navigation rail | ✅ Working |
| Episodes view | ✅ Working |
| Phone setup page (add addons from your phone) | ✅ Working |
| Settings screen | ✅ Working |
| Debrid services (through addons like AIOStreams) | ✅ Working |
| Switching audio and subtitle tracks | ✅ Working |
| Trailers | ✅ Working |
| Expanding focused poster | ✅ Working |
| TMDB integration | ✅ Working |
| MDBList integration | ✅ Working |
| Trakt | ✅ Working |
| Simkl | ✅ Working |
| Nuvio account sign-in and sync | ✅ Working |
| Sources with addon formatter text | ✅ Working but with no emojis |
| Badges (quality, HDR, codec, audio, size and Fusion) | ✅ Working |
| Continue Watching in landscape | ✅ Working |
| Collections import | ✅ Working |
| Nuvio collections | ✅ Working |
| Sync from the Roku to your Nuvio account | ✅ Working  |
| Profile pictures and theme color from Nuvio | ✅ Working |
| Landscape and square catalogs | ✅ Working |
| Auto-play (first source and regex pattern) | ✅ Working |
| Reuse last link and same source for next episode | ✅ Working |
| Preferred and secondary audio and subtitle languages | ✅ Working |
| Custom poster URL patterns | ✅ Working |
| English interface | ✅ Working |
| Portuguese interface | ✅ Working |
| French, German, Italian, Dutch, Polish, Turkish, Romanian, Czech and Hungarian interface | ✅ Working |
| New version notice | ✅ Working |
| Discover | ✅ Working |
| Recent searches | ✅ Working |
| Full-screen home trailer | ✅ Working |
| MDBList account (QR) | ✅ Working |
| Watch Party | ✅ Working |
| `*` options menu and removing Continue Watching items | ✅ Working |
| Collections with TMDB and Trakt sources | ✅ Working |
| Next episode card | ✅ Working |
| Are you still watching? | ✅ Working |
| Recommendations at the end of a movie | ✅ Working |
| Content warnings | ✅ Working |
| Skip intro, recap and credits | ✅ Working |
| Subtitle style and SDH filtering | ✅ Working |
| Subtitles menu by language, sync and Sync line | ✅ Working |
| Sources panel inside the player | ✅ Working |
| Star ratings | ✅ Working |
| Mark as watched sent to Trakt, Simkl and MDBList | ⚠️ Not tested yet |
| More Like This source (TMDB, Trakt, Simkl) | ✅ Working |
| Playback stats | ⚠️ Not tested yet |
| Next up in Continue Watching | ✅ Working |
| YouTube trailers in your language | ✅ Working |
| Episode options (`*` on an episode) | ✅ Working |
| Profile PIN | ✅ Working |
| Episodes panel in the player | ✅ Working |
| More like this and collection in details | ✅ Working |
| TorBox and Premiumize (cached torrents) | ✅ Working |
| Jellyfin and Emby | ✅ Working |
| Plex | ⚠️ Not tested yet |
| Simkl as Continue Watching source | ⚠️ Not tested yet |
| IPTV edition (M3U, Xtream, guide, favorites) | ✅ Working |
| IPTV movies and series (home rows, See all, search, details and Fix match) | ⚠️ Not tested yet |
| Browse the guide from the IPTV channel bar | ⚠️ Not tested yet |
| Picture size through the Roku TV picture menu (press * while watching) | ⚠️ Not tested yet |
| See all for Jellyfin, Emby and Plex libraries, and Your servers in Library | ⚠️ Not tested yet |
| Trakt, Simkl and MDBList separate for each profile | ⚠️ Not tested yet |
| Share an IPTV list with chosen profiles | ⚠️ Not tested yet |
| Performance mode (Automatic, Light, Normal) | ⚠️ Not tested yet |
| IPTV Lite edition | ⚠️ Not tested yet |
| Cloud library (TorBox, Premiumize, Real-Debrid) | ⚠️ Not tested yet |
| Ratings (Trakt, Simkl, MDBList) | ✅ Working |
| Continue Watching options | ✅ Working |
| MDBList key from your Nuvio account | ✅ Working |
| Change how it opens button | ✅ Working |
| Trakt or MDBList as Continue Watching and library source | ⚠️ Not tested yet |
| Trakt comments | ✅ Working |
| MDBList scrobbling | ⚠️ Not tested yet |
| Loading screen with status | ✅ Working |
| Try another source when one fails | ✅ Working |
| Modern, Classic and Grid home styles | ✅ Working |
| Home layout options (hero, poster titles, unreleased content, ratings) | ✅ Working |
| Modern and collapsed sidebar | ✅ Working |
| Custom accent color | ✅ Working |
| Ambient mode | ✅ Working |
| Remember last profile | ⚠️ Not tested yet |
| Audio support check and stereo-only filter | ✅ Working |
| Hide spoilers on unwatched episodes | ⚠️ Not tested yet |
| Shuffle button on series | ✅ Working |
| Episode ratings in the season list | ✅ Working |
| 24-hour clock | ⚠️ Not tested yet |
| Full release date on the movie page | ⚠️ Not tested yet |
| Roku Channel Store version (what's new notice, opening from Roku search) | ⚠️ Not tested yet |
| .ts movies and episodes (all audio tracks, fast seeking) | ✅ Working |
| Profiles created on the Roku saved to your Nuvio account | ⚠️ Not tested yet |
| Create and edit collections from the phone page (saved to your Nuvio account) | ⚠️ Not tested yet |
| "External" tag on subtitles and System as preferred subtitle language | ⚠️ Not tested yet |
| Season posters on the series page | ⚠️ Not tested yet |
| Diagnostics screen (Settings → About) | ⚠️ Not tested yet |
| Library split by category | ⚠️ Not tested yet |
| Subtitles requested with the file name, size and hash | ⚠️ Not tested yet |

### Known limitations

- Roku can only play direct links. Torrent and magnet links only play when they're already cached on your TorBox or Premiumize account (**Settings → Connected services**). The rest, and external links, are skipped.
- Playable formats depend on your Roku model (MP4, MKV, HLS and DASH are the usual ones).
- Some Roku models, like the Roku Express, can't decode some video codecs, such as HEVC (x265), 10-bit or HDR. The channel checks what your Roku can play, and auto-play never picks those sources, even if they match your regex. If you pick one yourself it may fail with "the connection dropped" or a codec error. **Settings → About** in the channel shows your Roku model and whether it can play HEVC.
- On 720p TVs the Roku scales the interface down, so focus frames and buttons look less sharp than on 1080p or 4K TVs.
- Roku can't decode TrueHD or DTS-HD audio, which most REMUX files use. Those audio tracks don't show up in the player. The channel prefers other sources for auto-play.
- 4K (HEVC above 1080p) only plays when your Roku and your TV are in 4K mode. Channels can't change the display mode, so set it on your Roku in **Settings → Display type → Auto detect** (in Spanish: **Ajustes → Tipo de pantalla → Detectar automáticamente**). If your TV supports 4K, the Roku will stay in 4K.
- Animated GIFs in collections only move on Roku models that support animated images. Older models show the cover image.
- With a Nuvio account you can have up to 6 profiles, like in Nuvio, and the main profile of the account can't be deleted from the Roku.
- Roku can't show emojis. Flag emojis in source descriptions are shown as the language name and other emojis are removed.
- Watch Party checks the room every 2.5 seconds and sends play, pause and seek changes right away, so playback can be 1 or 2 seconds apart from other people.
- Nuvio plugins are not available, because they need JavaScript and Roku can't run it.

## Install

### From the Roku Channel Store (recommended)

1. On your Roku, go to **Streaming Store** (or **Search**) and search for **Nuvio TV**. You can also open the [Nuvio TV page on the Roku Channel Store](https://channelstore.roku.com/details/ecc53316c7c9f9a329cd5c50a61d9e13:037650bde6a51ccb99e22852d4b0b62e/nuvio-tv) on your phone or computer and add it from there with your Roku account.
2. Choose **Add app**. Nuvio TV shows up on your Roku home screen.
3. **Updating.** The store version updates by itself. After each update you'll see a "Nuvio TV was updated" notice with what's new.

The store has the regular edition. The IPTV editions (Live TV with M3U and Xtream) are only available by sideloading.

### Sideloading (Developer Mode)

Use this for the IPTV editions or to try new versions before they reach the store. You only need to enable Developer Mode once.

1. **Download the channel.** Get the latest `.zip` from the [Releases](../../releases) page. Don't unzip it.
   There are three zips: `NuvioTV-Roku-<version>-beta.zip` is the regular channel and `NuvioTV-Roku-<version>-IPTV.zip` is the same channel plus Live TV (M3U and Xtream). `NuvioTV-Roku-<version>-IPTV-Lite.zip` is the IPTV edition for Rokus that freeze or close with very big playlists. Install only one of them.
2. **Enable Developer Mode.** With your Roku remote, press: `Home` ×3, `Up` ×2, `Right`, `Left`, `Right`, `Left`, `Right`. Accept the agreement, choose a password and let the Roku restart. Write down the IP address it shows (for example `192.168.1.50`).
3. **Open the installer.** On a computer or phone on the same Wi-Fi, open `http://YOUR_ROKU_IP` in a browser. Sign in with the user `rokudev` and the password you chose.
4. **Upload the zip.** Click **Upload**, pick the `.zip` you downloaded and click **Install with zip**. The channel opens by itself when it's done.
5. **Updating.** Repeat steps 3 and 4 with the new `.zip`. Your profiles and addons are kept.

Only one sideloaded channel can be installed at a time. It shows up on your Roku home screen as **Nuvio TV**.

## Setup

When the channel is open, go to `http://YOUR_ROKU_IP:8888` on a phone or computer on the same Wi-Fi. From there you can:

- Add addons (paste the `manifest.json` address) or import a collection
- Show, hide and reorder home rows
- Create profiles
- Sign in to your Nuvio account
- Paste your own TMDB or MDBList key (optional)
- Set the auto-play regex, custom poster pattern and Fusion badges

You can also add an addon from your computer with Roku's External Control: `curl -d "" "http://YOUR_ROKU_IP:8060/launch/dev?addon_url=ADDON_MANIFEST_URL"`

### API keys and accounts

The release `.zip` already includes the Trakt and Simkl keys. TMDB only works with your own key:

| Service | What you need to do |
| --- | --- |
| TMDB | Optional. It turns on when your Nuvio account has a TMDB key, or when you paste your own free key from [themoviedb.org](https://www.themoviedb.org) on the phone page (Account) or type it on the Roku in **Settings → Integrations**. Without it, titles and descriptions come from your addons. |
| MDBList | Connect your account with the QR code in **Settings → Integrations → MDBList account**, or use your free key from [mdblist.com](https://mdblist.com): paste it on the phone page (Account), type it on the Roku in **Settings → Integrations**, or it comes in automatically if it's saved in your Nuvio account. |
| Trakt | Link your account on the Roku in **Settings → Tracking** and enter the code. |
| Simkl | Link your account on the Roku in **Settings → Tracking** and enter the code. |
| TorBox | Optional. Link it with the QR code in **Settings → Connected services**, enter your API key there, or it comes in automatically if it's saved in your Nuvio account. |
| Premiumize | Optional. Enter your API key from premiumize.me in **Settings → Connected services**, or it comes in automatically if it's saved in your Nuvio account. |
| Real-Debrid | Optional. Enter your API key from [real-debrid.com/apitoken](https://real-debrid.com/apitoken) in **Settings → Connected services**. For now it's only used for the cloud library. |
| Jellyfin or Emby | Optional. Sign in with your server address, username and password in **Settings → Media servers**. |
| Plex | Optional. In **Settings → Media servers → Plex**, go to plex.tv/link and enter the code shown on the TV. |
| IPTV (IPTV edition only) | Add your M3U playlist or Xtream account in **Settings → Live TV** or in the **Live TV** tab of the phone page. |

### Nuvio account

Sign in from **Settings → Account** on the Roku (QR code) or from the phone page (email and password). The Roku brings your profiles, profile pictures, addons, library, Continue Watching, collections, home catalogs and your Nuvio TV settings (audio and subtitle languages, auto-play rules, badges, custom posters, trailers, theme color and more). It syncs every time the channel opens, and changes you make on the Roku are sent back to your account a few seconds later.

You can also connect to a [self-hosted Nuvio server](https://github.com/NuvioMedia/self-host) from the phone page (**Account → Your own server**).

## Building from source

The channel is plain BrightScript and SceneGraph, so there is nothing to compile. Zip these files and folders from the repository root and sideload the result:

```
zip -r NuvioTV-Roku.zip manifest source components images web locale LICENSE
```

For the IPTV edition, add this line to `manifest` before zipping (you can also change `title`):

```
edition=iptv
```

For the IPTV Lite edition, also add `lite=1`.

### Translations

Interface text is written in Spanish in the code and translated through the files in `locale/` (`en.json`, `pt.json`, `fr.json`, `de.json`, `it.json`, `nl.json`, `pl.json`, `tr.json`, `ro.json`, `cs.json` and `hu.json`). The new languages reuse the Nuvio TV translations where the text is the same, and the rest was translated for this channel, so some phrases may sound off. Languages with other alphabets (like Russian, Greek, Arabic, Chinese or Japanese) aren't included because the Roku system font may not show them. Pull requests that add or improve translations are welcome.

## Contributing

Bug reports, problems, ideas and feature requests are all very welcome. Open an issue and include your Roku model and OS version (**Settings → System → About**).

**New testers are very welcome too!** If you have a Roku and some time, try the features marked **Not tested yet** and tell me what works and what doesn't.

## Credits and license

- Based on [Nuvio](https://github.com/NuvioMedia) by the Nuvio team. Nuvio name and logos belong to their owners.
- Subtitle, debrid and TorBox improvements by [@BenedettiLucca](https://github.com/BenedettiLucca) ([PR #32](https://github.com/Esmequiinn/NuvioTVSmart-Roku/pull/32)).
- Discover catalogs fix by [@JoshRob297](https://github.com/JoshRob297) ([PR #33](https://github.com/Esmequiinn/NuvioTVSmart-Roku/pull/33)).
- Fix for the home loading over and over after picking a profile by [@Tvpstone](https://github.com/Tvpstone) ([PR #42](https://github.com/Esmequiinn/NuvioTVSmart-Roku/pull/42)).
- 24-hour clock idea by [@mackay508](https://github.com/mackay508) ([PR #43](https://github.com/Esmequiinn/NuvioTVSmart-Roku/pull/43)).
- Licensed under the [GNU General Public License v3.0](LICENSE).
- Thanks to everyone who reports bugs and tests new versions.
