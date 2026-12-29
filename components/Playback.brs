sub openDetails(item as object)
    Poster_Stop()
    m.autoCount = 0
    hideExpanded()
    m.ctx = {
        kind: item.itemType
        metaId: item.metaId
        videoId: ""
        videoIds: []
        title: item.title
        poster: Details_Poster(item)
        background: Img_Sized(Str_Of(item.background), "w1280")
        logo: Img_Sized(Str_Of(item.logo), "w500")
        description: item.description
        rating: item.rating
        metaLine: item.metaLine
        episodeLabel: ""
        resumeVideo: item.videoId
        resumeLabel: item.episodeLabel
        resumeAlt: item.altIds
        fromStart: false
        imdb: ""
        meta: invalid
        metaReady: false
        pending: ""
        seasons: []
        subs: []
        streams: []
        pool: []
        bingePrefer: ""
        trailer: invalid
        originalLang: ""
        nextAuto: false
    }
    m.trailerTask = invalid
    if Left(m.ctx.metaId, 2) = "tt" then m.ctx.imdb = m.ctx.metaId
    m.detailsOpen = true
    Gif_Hide()
    m.details.visible = true
    first = heroData(item, m.metaCache[item.metaId])
    if m.metaCache[item.metaId] <> invalid then first.ratings = m.metaCache[item.metaId].ratings
    m.details.data = first
    m.details.extra = {}
    m.details.status = L("Cargando información...")
    renderDetailButtons()
    m.details.focusIndex = 0
    m.details.setFocus(true)
    m.metaTask = CreateObject("roSGNode", "MetaTask")
    m.metaTask.manifests = m.manifests
    m.metaTask.kind = m.ctx.kind
    m.metaTask.metaId = m.ctx.metaId
    m.metaTask.withComments = true
    m.metaTask.observeField("meta", "onDetailsMeta")
    m.metaTask.observeField("comments", "onDetailsComments")
    m.metaTask.control = "RUN"
    Rate_Refresh(false)
end sub

function Details_Poster(item as object) as string
    cached = m.metaCache[item.metaId]
    if cached <> invalid and Str_Of(cached.poster) <> "" then return cached.poster
    if item.hasField("portrait") and item.portrait <> "" then return item.portrait
    parent = item.getParent()
    landscape = parent <> invalid and ((parent.hasField("shape") and parent.shape <> "" and parent.shape <> "poster") or parent.id = "cw")
    if not landscape
        if item.hasField("remote") and item.remote <> "" then return item.remote
        return item.HDPosterUrl
    end if
    if Left(item.metaId, 2) = "tt" then return "https://images.metahub.space/poster/medium/" + item.metaId.Split(":")[0] + "/img"
    return ""
end function

sub closeDetails(refocus as boolean)
    m.detailsOpen = false
    m.details.visible = false
    m.details.trailer = {}
    m.metaTask = invalid
    m.trailerTask = invalid
    if refocus
        if m.page = "home" then refreshContinueRow()
        if m.page = "library" then buildLibrary()
        focusCurrent()
    end if
end sub

sub onDetailsBack()
    m.lastAct = "onDetailsBack"
    if m.busy
        cancelBusy()
        return
    end if
    closeDetails(true)
end sub

sub onDetailsMeta(event as object)
    m.lastAct = "onDetailsMeta"
    task = event.getRoSGNode()
    if m.metaTask = invalid or not task.isSameNode(m.metaTask) then return
    m.metaTask = invalid
    m.commentTask = task
    meta = task.meta
    if meta = invalid then meta = {}
    cacheMeta(m.ctx.metaId, meta)
    m.ctx.meta = meta
    m.ctx.metaReady = true
    if Str_Of(meta.imdb) <> "" then m.ctx.imdb = meta.imdb
    if Left(m.ctx.metaId, 4) = "iptv" and Str_Of(meta.iptv) <> ""
        m.ctx.iptv = Str_Of(meta.iptv)
        newId = Str_Of(meta.imdb)
        if Left(newId, 2) <> "tt" then newId = Str_Of(meta.id)
        if newId <> "" and newId <> m.ctx.metaId
            m.ctx.metaId = newId
            if Str_Of(meta.name) <> "" then m.ctx.title = Str_Of(meta.name)
            cacheMeta(m.ctx.metaId, meta)
        end if
    end if
    if LCase(Left(m.ctx.metaId, 5)) = "tmdb:" and Left(Str_Of(meta.imdb), 2) = "tt"
        m.ctx.metaId = meta.imdb
        cacheMeta(m.ctx.metaId, meta)
    end if
    if m.ctx.title = "" then m.ctx.title = Str_Of(meta.name)
    if Str_Of(meta.poster) <> ""
        m.ctx.poster = Str_Of(meta.poster)
        St_FixLibraryPoster(m.ctx.metaId, m.ctx.poster)
    end if
    if Str_Of(meta.background) <> "" then m.ctx.background = meta.background
    if Str_Of(meta.logo) <> ""
        logoUrl = Img_Sized(Str_Of(meta.logo), "w500")
        m.ctx.logo = logoUrl
        if m.player.visible then m.player.logo = Logo_Local(logoUrl)
    end if
    if Str_Of(meta.description) <> "" then m.ctx.description = Str_OneLine(meta.description)
    m.ctx.metaLine = Meta_Line(m.ctx.kind, meta)
    m.ctx.originalLang = Str_Of(meta.originalLanguage)
    startTrailerLookup(meta)
    if m.player.visible
        desc = m.ctx.description
        line = m.ctx.metaLine
        if Str_Of(m.ctx.episodeLabel) <> ""
            line = m.ctx.episodeLabel
            if m.ctx.episodeMeta <> invalid and Str_Of(m.ctx.episodeMeta.overview) <> "" then desc = m.ctx.episodeMeta.overview
        end if
        m.player.metaPatch = { metaLine: line, description: desc, background: m.ctx.background, isSeries: isSeries() }
    end if
    videos = []
    if type(meta.videos) = "roArray" then videos = meta.videos
    if LCase(m.ctx.kind) <> "movie" and videos.Count() > 0 then m.ctx.seasons = groupSeasons(videos)
    m.details.data = {
        title: m.ctx.title
        logo: m.ctx.logo
        background: m.ctx.background
        rating: Str_Of(meta.imdbRating)
        metaLine: Meta_Line(m.ctx.kind, meta, Bool_Of(St_Pref("fullDate"), true))
        description: m.ctx.description
        ratings: meta.ratings
    }
    m.details.status = ""
    renderDetailButtons()
    Details_Extra()
    if m.ctx.pending <> ""
        action = m.ctx.pending
        m.ctx.pending = ""
        hideBusy()
        runDetailAction(action)
    end if
end sub

sub onDetailsComments(event as object)
    m.lastAct = "onDetailsComments"
    task = event.getRoSGNode()
    if m.commentTask = invalid or not task.isSameNode(m.commentTask) then return
    m.commentTask = invalid
    list = task.comments
    if type(list) <> "roArray" or list.Count() = 0 or m.ctx = invalid or type(m.ctx.meta) <> "roAssociativeArray" then return
    meta = m.ctx.meta
    meta.comments = list
    m.ctx.meta = meta
    cacheMeta(m.ctx.metaId, meta)
    if not m.details.visible then return
    ex = m.details.extra
    if type(ex) <> "roAssociativeArray" then return
    ex.comments = list
    ex.keep = true
    m.details.extra = ex
end sub

sub Details_Extra()
    meta = m.ctx.meta
    if meta = invalid then return
    rateSrc = Rate_Source(St_Integrations())
    extra = { seasons: [], cast: [], crew: "", seasonIndex: 0, hideSpoilers: Bool_Of(St_Pref("hideSpoilers"), false), rateEp: rateSrc <> "" and Rate_Episodes(rateSrc) }
    entry = resumeEntry()
    resumeId = ""
    if entry <> invalid then resumeId = Str_Of(entry.videoId)
    watched = St_Watched()
    fallbackThumb = Str_Of(m.ctx.background)
    posterCount = 0
    if isSeries()
        for si = 0 to m.ctx.seasons.Count() - 1
            season = m.ctx.seasons[si]
            eps = []
            for each v in season.episodes
                num = ToInt(v.episode, -1)
                code = ""
                if num >= 0 then code = "E" + num.ToStr()
                name = episodeTitle(v)
                if name = "" and num >= 0 then name = L("Episodio ") + num.ToStr()
                overview = Str_OneLine(v.overview)
                if overview = "" then overview = Str_OneLine(v.description)
                parts = []
                released = Left(Str_Of(v.released), 10)
                if released <> "" then parts.Push(Fmt_Date(released))
                runtime = ToInt(v.runtime, 0)
                if runtime > 0 then parts.Push(runtime.ToStr() + L(" min"))
                thumb = Str_Of(v.thumbnail)
                if thumb = "" then thumb = fallbackThumb
                progress = 0.0
                if v.id = resumeId and ToInt(entry.duration, 0) > 0 then progress = ToInt(entry.position, 0) / ToInt(entry.duration, 1)
                seen = watched.DoesExist(St_WatchedKey(m.ctx.metaId, v.season, v.episode))
                mine = 0
                if extra.rateEp then mine = Rate_Get("series", m.ctx.metaId, ToInt(v.season, 0), ToInt(v.episode, 0))
                eps.Push({ id: v.id, code: code, name: name, overview: overview, meta: parts.Join("  ·  "), thumb: thumb, progress: progress, watched: seen, s: ToInt(v.season, -1), rating: Rating_Text(v.rating), ratingSrc: Str_Of(v.ratingSrc), mine: mine })
                if v.id = resumeId then extra.seasonIndex = si
            end for
            poster = ""
            if type(meta.seasonPosters) = "roAssociativeArray" then poster = Str_Of(meta.seasonPosters["s" + ToInt(season.season, -1).ToStr()])
            if poster <> "" then posterCount = posterCount + 1
            if poster = "" then poster = Str_Of(m.ctx.poster)
            extra.seasons.Push({ label: season.label, episodes: eps, poster: poster })
        end for
        extra.seasonPosters = posterCount > 0 and Bool_Of(St_Pref("seasonPosters"), false)
    end if
    if type(meta.cast) = "roArray" then extra.cast = meta.cast
    if type(meta.moreLike) = "roArray" then extra.moreLike = meta.moreLike
    if type(meta.comments) = "roArray" then extra.comments = meta.comments
    if type(meta.collection) = "roAssociativeArray" then extra.collection = meta.collection
    if type(meta.companies) = "roArray" then extra.companies = meta.companies
    if type(meta.networks) = "roArray" then extra.networks = meta.networks
    if type(meta.directors) = "roArray" and meta.directors.Count() > 0
        extra.crew = L("Dirección: ") + meta.directors.Join(", ")
    else if type(meta.creators) = "roArray" and meta.creators.Count() > 0
        extra.crew = L("Creada por: ") + meta.creators.Join(", ")
    end if
    m.details.extra = extra
end sub

function isSeries() as boolean
    return m.ctx.seasons <> invalid and m.ctx.seasons.Count() > 0
end function

function resumeEntry() as dynamic
    for each e in St_ProgressView()
        if e.metaId = m.ctx.metaId then return e
    end for
    return invalid
end function

sub renderDetailButtons()
    buttons = []
    entry = resumeEntry()
    playLabel = L("Reproducir")
    if entry <> invalid
        if Bool_Of(entry.nextUp, false)
            playLabel = L("Reproducir  ") + Str_Of(entry.episode)
        else if Str_Of(entry.episode) <> ""
            playLabel = L("Continuar  ") + Str_Of(entry.episode)
        else
            playLabel = L("Continuar desde ") + Fmt_Time(ToInt(entry.position, 0))
        end if
    else if isSeries()
        first = firstEpisode()
        if first <> invalid then playLabel = L("Reproducir  ") + first.label
    end if
    if Len(playLabel) > 34
        parts = playLabel.Split("  ")
        if parts.Count() >= 3 then playLabel = parts[0] + "  " + parts[1]
    end if
    if Len(playLabel) > 48 then playLabel = Left(playLabel, 46) + "..."
    buttons.Push({ id: "play", icon: "pkg:/images/ic_play.png", label: playLabel })
    if m.ctx.trailer <> invalid and Bool_Of(St_Pref("trailerButton"), true) then buttons.Push({ id: "trailer", icon: "pkg:/images/ic_trailer.png", label: L("Tráiler") })
    if entry <> invalid and not Bool_Of(entry.nextUp, false) then buttons.Push({ id: "restart", icon: "pkg:/images/ic_next.png", label: L("Desde el inicio") })
    if isSeries() and Bool_Of(St_Pref("shuffleButton"), true) then buttons.Push({ id: "shuffle", icon: "pkg:/images/ic_shuffle.png", label: L("Aleatorio") })
    if Rate_Source(St_Integrations()) <> "" and Rate_IdsFor(m.ctx.metaId).Count() > 0
        mine = Rate_Get(m.ctx.kind, m.ctx.metaId, 0, 0)
        if mine > 0
            buttons.Push({ id: "rate", icon: "pkg:/images/ic_star.png", label: L("Tu calificación") + "  " + mine.ToStr() + "/10" })
        else
            buttons.Push({ id: "rate", icon: "pkg:/images/ic_star.png", label: L("Calificar") })
        end if
    end if
    if St_InLibrary(m.ctx.metaId)
        buttons.Push({ id: "library", icon: "pkg:/images/ic_check.png", label: L("En Mi lista") })
    else
        buttons.Push({ id: "library", icon: "pkg:/images/ic_add.png", label: L("Mi lista") })
    end if
    m.details.buttons = buttons
end sub

sub onDetailsSelected()
    m.lastAct = "onDetailsSelected"
    if m.busy then return
    runDetailAction(m.details.selected)
end sub

sub runDetailAction(action as string)
    if Left(action, 6) = "epact:"
        EpAct_Run(action)
        return
    end if
    if Left(action, 3) = "ep:"
        m.ctx.fromStart = false
        pickEpisodeById(Mid(action, 4))
        return
    end if
    if action = "trailer"
        if m.ctx.trailer <> invalid then openTrailer(m.ctx.trailer)
        return
    end if
    if action = "rate"
        Rate_Open(m.ctx.kind, m.ctx.metaId, 0, 0, m.ctx.title)
        return
    end if
    if Left(action, 5) = "cast:"
        Cast_Open(ToInt(Mid(action, 6), -1))
        return
    end if
    if Left(action, 9) = "comments:"
        Comment_Open(ToInt(Mid(action, 10), -1))
        return
    end if
    if Left(action, 5) = "more:" or Left(action, 5) = "coll:"
        Related_Open(action)
        return
    end if
    if Left(action, 4) = "org:"
        Org_Open(ToInt(Mid(action, 5), -1))
        return
    end if
    if action = "manual"
        m.ctx.forceManual = true
        action = "play"
    end if
    if action = "library"
        added = St_ToggleLibrary({ id: m.ctx.metaId, kind: m.ctx.kind, name: m.ctx.title, poster: m.ctx.poster })
        renderDetailButtons()
        if added
            m.details.status = L("Agregado a Mi lista.")
        else
            m.details.status = L("Quitado de Mi lista.")
        end if
        return
    end if
    if not m.ctx.metaReady and LCase(m.ctx.kind) <> "movie"
        m.ctx.pending = action
        showBusy(L("Cargando información..."))
        return
    end if
    if not m.ctx.metaReady and Left(m.ctx.metaId, 2) <> "tt"
        m.ctx.pending = action
        showBusy(L("Cargando información..."))
        return
    end if
    if action = "episodes"
        openEpisodes()
    else if action = "play" or action = "restart"
        m.ctx.fromStart = action = "restart"
        playMain()
    else if action = "shuffle"
        Shuffle_Play()
    else if action = "partyPlay"
        Party_PlayMedia()
    end if
end sub

sub Shuffle_Play()
    today = CreateObject("roDateTime").ToISOString()
    today = Left(today, 10)
    pool = []
    for each season in m.ctx.seasons
        for each v in season.episodes
            released = Left(Str_Of(v.released), 10)
            if ToInt(v.season, 0) > 0 and (released = "" or released <= today) then pool.Push(v)
        end for
    end for
    if pool.Count() = 0
        m.details.status = L("No hay episodios para elegir al azar.")
        return
    end if
    pick = pool[Rnd(pool.Count()) - 1]
    m.ctx.fromStart = true
    pickEpisodeById(Str_Of(pick.id))
end sub

sub EpAct_Run(action as string)
    rest = Mid(action, 7)
    cut = Instr(1, rest, ":")
    if cut = 0 then return
    act = Left(rest, cut - 1)
    vid = Mid(rest, cut + 1)
    if act = "play" or act = "manual" or act = "restart"
        m.ctx.fromStart = act = "restart"
        if act = "manual" then m.ctx.forceManual = true
        pickEpisodeById(vid)
        return
    end if
    if not isSeries() then return
    if act = "rate"
        for each season in m.ctx.seasons
            for each v in season.episodes
                if v.id = vid
                    s = ToInt(v.season, 0)
                    e = ToInt(v.episode, 0)
                    Rate_Open("series", m.ctx.metaId, s, e, m.ctx.title + "  ·  " + L("T") + s.ToStr() + ":E" + e.ToStr())
                end if
            end for
        end for
        return
    end if
    target = invalid
    for each season in m.ctx.seasons
        for i = 0 to season.episodes.Count() - 1
            if season.episodes[i].id = vid then target = { season: season, index: i }
        end for
    end for
    if target = invalid then return
    eps = target.season.episodes
    pick = []
    if act = "watched" or act = "unwatched"
        pick.Push(eps[target.index])
    else if act = "seasonon" or act = "seasonoff"
        pick = eps
    else if act = "prev"
        for i = 0 to target.index - 1
            pick.Push(eps[i])
        end for
    end if
    on = act = "watched" or act = "seasonon" or act = "prev"
    items = []
    for each v in pick
        if ToInt(v.season, -1) >= 0 and ToInt(v.episode, -1) > 0 then items.Push({ id: m.ctx.metaId, kind: "series", title: m.ctx.title, season: ToInt(v.season, 0), episode: ToInt(v.episode, 0) })
    end for
    if items.Count() = 0 then return
    St_SetWatched(items, on)
    entry = resumeEntry()
    if on and entry <> invalid
        for each v in pick
            if v.id = Str_Of(entry.videoId) then St_RemoveProgress(m.ctx.metaId)
        end for
    end if
    if on then Toast_Show(L("Marcado como visto.")) else Toast_Show(L("Marcado como no visto."))
    refreshContinueRow()
    Progress_Soon()
    Details_Extra()
    ex = m.details.extra
    ex.keep = true
    m.details.extra = ex
    renderDetailButtons()
end sub

sub Org_Open(index as integer)
    ex = m.details.extra
    list = []
    if type(ex.networks) = "roArray" then list.Append(ex.networks)
    if type(ex.companies) = "roArray" then list.Append(ex.companies)
    if index < 0 or index >= list.Count() then return
    org = list[index]
    id = Str_Any(org.id)
    name = Str_Of(org.name)
    if id = "" then return
    nets = 0
    if type(ex.networks) = "roArray" then nets = ex.networks.Count()
    sources = []
    if index < nets
        sources.Push({ provider: "tmdb", tmdbSourceType: "NETWORK", tmdbId: id, mediaType: "TV", title: L("Series") })
    else
        sources.Push({ provider: "tmdb", tmdbSourceType: "COMPANY", tmdbId: id, mediaType: "MOVIE", title: L("Películas") })
        sources.Push({ provider: "tmdb", tmdbSourceType: "COMPANY", tmdbId: id, mediaType: "TV", title: L("Series") })
    end if
    closeDetails(false)
    Folder_Load(name, { title: name, sources: sources })
end sub

sub Related_Open(action as string)
    ex = m.details.extra
    list = invalid
    if Left(action, 5) = "more:" then list = ex.moreLike
    if Left(action, 5) = "coll:" and type(ex.collection) = "roAssociativeArray" then list = ex.collection.items
    index = ToInt(Mid(action, 6), -1)
    if type(list) <> "roArray" or index < 0 or index >= list.Count() then return
    r = list[index]
    item = CreateObject("roSGNode", "ContentNode")
    item.title = Str_Of(r.name)
    item.HDPosterUrl = Str_Of(r.poster)
    item.addFields({ itemType: Str_Of(r.kind), metaId: Str_Of(r.id), videoId: "", background: Str_Of(r.background), metaLine: "", episodeLabel: "", progress: 0.0, logo: "", rating: "", fallback: "", portrait: Str_Of(r.poster) })
    closeDetails(false)
    openDetails(item)
end sub

sub Cast_Open(index as integer)
    meta = m.ctx.meta
    if meta = invalid or type(meta.cast) <> "roArray" or index < 0 or index >= meta.cast.Count() then return
    person = meta.cast[index]
    name = Str_Of(person.name)
    if name = "" then return
    if Str_Of(person.id) = "" and Key_Tmdb(St_Integrations()) = ""
        showMessage(name, L("Para ver sus películas y series necesitas TMDB activado."))
        return
    end if
    closeDetails(false)
    Folder_Load(name, { title: name, sources: [{ provider: "tmdb", tmdbSourceType: "PERSON", tmdbId: Str_Any(person.id), personName: name, title: L("Películas y series") }] })
end sub

sub openEpisodes()
    if not isSeries() then return
    seasonIndex = -1
    entry = resumeEntry()
    if entry <> invalid
        for i = 0 to m.ctx.seasons.Count() - 1
            for each v in m.ctx.seasons[i].episodes
                if v.id = entry.videoId then seasonIndex = i
            end for
        end for
    end if
    if m.ctx.seasons.Count() = 1
        openMenu("episodes", { season: 0 })
    else if seasonIndex >= 0
        openMenu("seasons", {})
        m.stack.Peek().focus = seasonIndex
        openMenu("episodes", { season: seasonIndex })
    else
        openMenu("seasons", {})
    end if
end sub

function firstEpisode() as dynamic
    if not isSeries() then return invalid
    season = m.ctx.seasons[0]
    if season.episodes.Count() = 0 then return invalid
    v = season.episodes[0]
    return { season: 0, video: v, label: episodeLabelFor(season, v) }
end function

function episodeLabelFor(season as object, v as object) as string
    num = ToInt(v.episode, -1)
    s = season.season
    label = ""
    if s > 0 and num >= 0
        label = L("T") + s.ToStr() + ":E" + num.ToStr()
    else if num >= 0
        label = season.label + " E" + num.ToStr()
    else
        label = season.label
    end if
    name = episodeTitle(v)
    if name <> "" then label = label + "  " + name
    return label
end function

sub playMain()
    pick = m.ctx.cwPick
    m.ctx.cwPick = invalid
    if type(pick) = "roAssociativeArray" and isSeries() and not m.ctx.fromStart
        if Bool_Of(pick.nextUp, false)
            m.ctx.fromStart = true
        else if ToInt(pick.at, 0) > 0
            m.ctx.cwAt = ToInt(pick.at, 0)
        end if
        pickEpisodeById(pick.videoId)
        return
    end if
    if isSeries()
        entry = resumeEntry()
        if entry <> invalid and (not m.ctx.fromStart or Bool_Of(m.ctx.restartSame, false))
            pickEpisodeById(Str_Of(entry.videoId))
            return
        end if
        first = firstEpisode()
        if first <> invalid
            pickEpisodeById(first.video.id)
            return
        end if
    end if
    ids = [m.ctx.imdb]
    meta = m.ctx.meta
    if meta <> invalid and IsStr(meta.defaultVideoId) then ids.Push(meta.defaultVideoId)
    setVideo(m.ctx.metaId, ids)
    m.ctx.episodeLabel = ""
    m.ctx.epSeason = -1
    m.ctx.epEpisode = -1
    fetchStreams()
end sub

sub pickEpisodeById(videoId as string)
    for each season in m.ctx.seasons
        for each v in season.episodes
            if v.id = videoId
                pickEpisodeVideo(season, v)
                return
            end if
        end for
    end for
    setVideo(videoId, [])
    fetchStreams()
end sub

sub pickEpisodeVideo(season as object, v as object)
    m.ctx.episodeLabel = episodeLabelFor(season, v)
    m.ctx.episodeMeta = { name: episodeTitle(v), overview: Str_OneLine(v.overview), thumbnail: Str_Of(v.thumbnail) }
    ids = []
    s = ToInt(v.season, -1)
    e = ToInt(v.episode, -1)
    m.ctx.epSeason = s
    m.ctx.epEpisode = e
    if m.ctx.imdb <> "" and s >= 0 and e >= 0 then ids.Push(m.ctx.imdb + ":" + s.ToStr() + ":" + e.ToStr())
    setVideo(v.id, ids)
    fetchStreams()
end sub

function nextEpisode() as dynamic
    found = false
    if type(m.ctx.seasons) <> "roArray" then return invalid
    for each season in m.ctx.seasons
        if type(season.episodes) <> "roArray" then return invalid
        for each v in season.episodes
            if found then return { season: season, video: v }
            if v.id = m.ctx.videoId then found = true
        end for
    end for
    return invalid
end function

sub setVideo(primary as string, ids as object)
    m.ctx.nextUpSaved = false
    m.ctx.watchedSaved = false
    all = [primary]
    for each id in ids
        all.Push(id)
    end for
    m.ctx.videoId = primary
    m.ctx.videoIds = Addon_UniqueIds(all)
end sub

function groupSeasons(videos as object) as object
    map = {}
    order = []
    for each v in videos
        if type(v) = "roAssociativeArray" and IsStr(v.id)
            season = ToInt(v.season, -1)
            key = "s" + season.ToStr()
            if not map.DoesExist(key)
                map[key] = []
                order.Push(season)
            end if
            map[key].Push(v)
        end if
    end for
    sorted = []
    for each s in order
        if s > 0 then insertSorted(sorted, s)
    end for
    for each s in order
        if s <= 0 then sorted.Push(s)
    end for
    result = []
    for each s in sorted
        eps = map["s" + s.ToStr()]
        label = L("Temporada ") + s.ToStr()
        if s = 0 then label = L("Especiales")
        if s < 0 then label = "Videos"
        result.Push({ season: s, label: label, episodes: sortEpisodes(eps) })
    end for
    return result
end function

sub insertSorted(list as object, value as integer)
    idx = list.Count()
    for i = 0 to list.Count() - 1
        if value < list[i]
            idx = i
            exit for
        end if
    end for
    list.Push(value)
    j = list.Count() - 1
    while j > idx
        list[j] = list[j - 1]
        j = j - 1
    end while
    list[idx] = value
end sub

function sortEpisodes(eps as object) as object
    numbered = true
    for each e in eps
        if ToInt(e.episode, -1) < 0 then numbered = false
    end for
    if not numbered then return eps
    out = []
    for each e in eps
        n = ToInt(e.episode, 0)
        idx = out.Count()
        for i = 0 to out.Count() - 1
            if n < ToInt(out[i].episode, 0)
                idx = i
                exit for
            end if
        end for
        out.Push(e)
        j = out.Count() - 1
        while j > idx
            out[j] = out[j - 1]
            j = j - 1
        end while
        out[idx] = e
    end for
    return out
end function

function episodeTitle(v as object) as string
    name = Str_Of(v.name)
    if name = "" then name = Str_Of(v.title)
    return name
end function

sub fetchStreams()
    ids = m.ctx.videoIds
    if type(ids) <> "roArray" or ids.Count() = 0 then ids = [m.ctx.videoId]
    m.ctx.subs = []
    m.ctx.subsWaited = false
    m.ctx.waitingSubs = false
    m.ctx.subsExtra = ""
    m.ctx.subsBetter = false
    m.ctx.pool = []
    m.ctx.streams = []
    m.ctx.loading = true
    m.ctx.decided = false
    m.ctx.reused = invalid
    m.ctx.timerFired = false
    m.ctx.skipped = 0
    m.ctx.auto = autoplayOptions()
    m.ctx.failovers = 0
    m.ctx.tried = {}
    m.autoTimer.control = "stop"
    pre = m.prefetch
    m.prefetch = invalid
    if pre <> invalid and pre.videoId = m.ctx.videoId and pre.task <> invalid
        m.streamTask = pre.task
        m.streamTask.observeField("batch", "onStreamBatch")
        m.streamTask.observeField("streams", "onStreamsLoaded")
        m.ctx.preDone = pre.task.streams <> invalid
    else
        m.ctx.preDone = false
        m.streamTask = CreateObject("roSGNode", "StreamTask")
        m.streamTask.manifests = m.manifests
        m.streamTask.kind = m.ctx.kind
        m.streamTask.videoIds = ids
        m.streamTask.title = Str_Of(m.ctx.title)
        m.streamTask.observeField("batch", "onStreamBatch")
        m.streamTask.observeField("streams", "onStreamsLoaded")
        m.streamTask.control = "RUN"
    end if
    m.subtitleTask = CreateObject("roSGNode", "SubtitleTask")
    m.subtitleTask.manifests = m.manifests
    m.subtitleTask.kind = m.ctx.kind
    m.subtitleTask.videoIds = ids
    m.subtitleTask.originalLang = Str_Of(m.ctx.originalLang)
    m.subtitleTask.tag = Str_Of(m.ctx.videoId)
    m.subtitleTask.observeField("subs", "onSubsLoaded")
    m.subtitleTask.control = "RUN"
    m.ctx.subsIds = ids

    cached = reusableLink()
    if cached <> invalid
        m.ctx.decided = true
        m.ctx.reused = cached
        m.ctx.reusedPlay = true
        m.ctx.streams = [cached]
        playStream(0, 0)
        return
    end if
    if Bool_Of(m.ctx.preDone, false)
        m.ctx.preDone = false
        Streams_Done(m.streamTask)
        if m.ctx.decided then return
        if not m.ctx.auto.active
            openStreams()
            return
        end if
    end if
    if m.ctx.auto.active
        Loader_Begin()
        timeout = m.ctx.auto.timeout
        if timeout > 0
            m.autoTimer.duration = timeout
            m.autoTimer.control = "start"
        end if
        return
    end if
    openStreams()
end sub

function autoplayOptions() as object
    mode = Str_Of(St_Pref("autoplayMode"))
    binge = ""
    if m.ctx.bingePrefer <> "" and Bool_Of(St_Pref("bingeNext"), true) then binge = m.ctx.bingePrefer
    if binge = "" and isSeries() and Bool_Of(St_Pref("bingeReuse"), false)
        saved = St_Link("b:" + m.ctx.metaId, 0)
        if saved <> invalid then binge = Str_Of(saved.binge)
    end if
    if m.ctx.nextAuto and mode = "manual" then mode = "first"
    if Bool_Of(m.ctx.forceManual, false)
        mode = "manual"
        binge = ""
    end if
    timeout = ToInt(St_Pref("autoplayTimeout"), 3)
    return {
        mode: mode
        file: Str_Of(m.ctx.partyFile)
        regex: Str_Of(St_Pref("autoplayRegex"))
        scope: Str_Of(St_Pref("autoplayScope"))
        addons: St_Pref("autoplayAddons")
        binge: binge
        noFallback: binge <> "" and m.ctx.nextAuto and not Bool_Of(St_Pref("bingeFallback"), true)
        timeout: timeout
        active: mode <> "manual" or binge <> ""
    }
end function

function reusableLink() as dynamic
    if m.ctx.nextAuto or Bool_Of(m.ctx.forceManual, false) then return invalid
    if not Bool_Of(St_Pref("reuseLink"), false) and not Bool_Of(m.ctx.direct, false) then return invalid
    hours = ToInt(St_Pref("reuseHours"), 24)
    if hours < 1 then hours = 24
    saved = St_Link("v:" + m.ctx.videoId, hours * 3600)
    if saved = invalid or type(saved.stream) <> "roAssociativeArray" then return invalid
    if Str_Of(saved.stream.url) = "" then return invalid
    return saved.stream
end function

sub onSubsLoaded(event as object)
    m.lastAct = "onSubsLoaded"
    task = event.getRoSGNode()
    if m.ctx = invalid or Str_Of(task.tag) <> Str_Of(m.ctx.videoId) then return
    better = Str_Of(task.extra) <> ""
    if better and Str_Of(task.extra) <> Str_Of(m.ctx.subsExtra) then return
    if better or not Bool_Of(m.ctx.subsBetter, false)
        subs = task.subs
        if subs <> invalid and (subs.Count() > 0 or m.ctx.subs = invalid) then m.ctx.subs = subs
        if better then m.ctx.subsBetter = true
        if m.player.visible then m.player.extraSubs = currentExternalSubs()
    end if
    if m.subtitleTask = invalid or not task.isSameNode(m.subtitleTask) then return
    m.subtitleTask = invalid
    if Bool_Of(m.ctx.waitingSubs, false)
        m.ctx.waitingSubs = false
        m.ctx.subsWaited = true
        m.subsWait.control = "stop"
        if m.player.visible then launchAttempt()
    end if
end sub

sub mergeStreams(incoming as object)
    if incoming = invalid then return
    for each s in incoming
        idx = m.ctx.pool.Count()
        for i = 0 to m.ctx.pool.Count() - 1
            if ToInt(m.ctx.pool[i].order, 0) > ToInt(s.order, 0)
                idx = i
                exit for
            end if
        end for
        m.ctx.pool.Push(s)
        j = m.ctx.pool.Count() - 1
        while j > idx
            m.ctx.pool[j] = m.ctx.pool[j - 1]
            j = j - 1
        end while
        m.ctx.pool[idx] = s
    end for
end sub

sub syncStreams()
    if m.ctx.reused <> invalid
        found = -1
        for i = 0 to m.ctx.pool.Count() - 1
            if m.ctx.pool[i].url = m.ctx.reused.url then found = i
        end for
        if m.ctx.loading then return
        list = []
        if found < 0 then list.Push(m.ctx.reused)
        for each s in m.ctx.pool
            list.Push(s)
        end for
        m.ctx.streams = Streams_CompatOrder(list)
        m.ctx.reused = invalid
    else
        m.ctx.streams = Streams_CompatOrder(m.ctx.pool)
    end if
    playing = Str_Of(m.ctx.playingUrl)
    if playing <> ""
        for i = 0 to m.ctx.streams.Count() - 1
            if m.ctx.streams[i].url = playing then m.ctx.sourceIndex = i
        end for
    end if
    if m.player.visible
        m.player.sources = sourceLabels()
    m.player.sourceCards = sourceCards()
        m.player.sourceCards = sourceCards()
        m.player.sourceIndex = ToInt(m.ctx.sourceIndex, 0)
    end if
    if m.streamsOpen
        m.streamsScreen.streams = m.ctx.streams
        m.streamsScreen.loading = m.ctx.loading
    end if
end sub

sub onStreamBatch(event as object)
    m.lastAct = "onStreamBatch"
    task = event.getRoSGNode()
    if m.streamTask = invalid or not task.isSameNode(m.streamTask) then return
    b = task.batch
    if b = invalid then return
    mergeStreams(b.streams)
    syncStreams()
    Subs_FromPool()
    if not m.ctx.decided and m.ctx.auto.active
        if m.ctx.auto.timeout = 0 or m.ctx.timerFired then tryAutoPick(false)
    end if
end sub

sub onAutoTimer()
    m.lastAct = "onAutoTimer"
    if m.ctx.decided or not m.ctx.loading then return
    m.ctx.timerFired = true
    tryAutoPick(false)
end sub

sub onStreamsLoaded(event as object)
    m.lastAct = "onStreamsLoaded"
    Streams_Done(event.getRoSGNode())
end sub

sub Streams_Done(task as object)
    if m.streamTask = invalid or not task.isSameNode(m.streamTask) then return
    m.streamTask = invalid
    m.ctx.loading = false
    m.ctx.skipped = task.skipped
    final = task.streams
    if final = invalid then final = []
    m.ctx.pool = final
    syncStreams()
    Subs_FromPool()
    if m.streamsOpen then m.streamsScreen.note = noStreamsText()
    if not m.ctx.decided and m.ctx.auto.active then tryAutoPick(true)
end sub

function noStreamsText() as string
    text = L("Ninguno de tus addons devolvió enlaces que Roku pueda reproducir para este título.")
    if m.ctx.skipped > 0 then text = text + L(" Se omitieron ") + m.ctx.skipped.ToStr() + L(" enlaces de tipo torrent o externos, que Roku no puede abrir.")
    return text
end function

sub tryAutoPick(final as boolean)
    index = Autoplay_Pick(m.ctx.streams, m.ctx.auto)
    if index >= 0
        Load_Status(L("Eligiendo fuente..."))
        m.ctx.decided = true
        m.ctx.reusedPlay = false
        m.autoTimer.control = "stop"
        hideBusy()
        playStream(index, 0)
        return
    end if
    if not final then return
    m.ctx.decided = true
    m.autoTimer.control = "stop"
    hideBusy()
    m.ctx.nextAuto = false
    if m.ctx.streams.Count() = 0
        if m.player.visible then closePlayer(false)
        showMessage(L("Sin enlaces"), noStreamsText())
        return
    end if
    if m.player.visible then closePlayer(false)
    openStreams()
end sub

sub openStreams()
    m.ctx.nextAuto = false
    if Bool_Of(m.ctx.refreshing, false) and m.streamsOpen
        m.streamsScreen.note = ""
        m.streamsScreen.loading = true
        return
    end if
    code = ""
    epTitle = ""
    if m.ctx.episodeLabel <> ""
        if ToInt(m.ctx.epSeason, -1) >= 0 and ToInt(m.ctx.epEpisode, -1) >= 0
            code = L("T") + m.ctx.epSeason.ToStr() + " E" + m.ctx.epEpisode.ToStr()
        else
            code = m.ctx.episodeLabel
        end if
        if m.ctx.episodeMeta <> invalid then epTitle = m.ctx.episodeMeta.name
    else
        code = m.ctx.metaLine
    end if
    resume = St_ResumeFor(m.ctx.videoId)
    resumeText = ""
    if resume > 0 then resumeText = Fmt_Time(resume)
    place = Str_Of(St_Pref("badgePlace"))
    m.streamsScreen.accent = m.accent
    m.streamsScreen.resume = resumeText
    m.streamsScreen.fromStart = m.ctx.fromStart
    m.streamsScreen.info = { title: m.ctx.title, logo: m.ctx.logo, background: m.ctx.background, code: code, episodeTitle: epTitle, place: place, showLogo: Bool_Of(St_Pref("addonLogo"), true) }
    m.streamsScreen.note = ""
    m.streamsScreen.loading = m.ctx.loading
    m.streamsScreen.streams = m.ctx.streams
    if not m.ctx.loading then m.streamsScreen.note = noStreamsText()
    m.streamsOpen = true
    m.streamsScreen.visible = true
    if m.top.dialog = invalid then m.streamsScreen.setFocus(true)
end sub

sub closeStreams(refocus as boolean)
    m.streamsOpen = false
    m.streamsScreen.visible = false
    m.streamTask = invalid
    m.autoTimer.control = "stop"
    if refocus then focusCurrent()
end sub

sub onStreamsEvent()
    m.lastAct = "onStreamsEvent"
    ev = m.streamsScreen.event
    if ev = invalid then return
    kind = Str_Of(ev.type)
    if kind = "back"
        closeStreams(true)
    else if kind = "play"
        m.ctx.decided = true
        m.ctx.reusedPlay = false
        m.ctx.failovers = 0
        m.ctx.tried = {}
        playStream(ToInt(ev.index, -1), 0)
    else if kind = "refresh"
        m.ctx.forceManual = true
        m.ctx.refreshing = true
        fetchStreams()
        m.ctx.refreshing = false
    else if kind = "toggleStart"
        m.ctx.fromStart = not m.ctx.fromStart
        m.streamsScreen.fromStart = m.ctx.fromStart
    end if
end sub

function sourceCards() as object
    out = []
    if type(m.ctx.streams) <> "roArray" then return out
    for each item in m.ctx.streams
        name = Str_OneLine(item.name)
        desc = Str_OneLine(item.desc)
        if name = "" then name = Str_Of(item.label)
        badges = []
        if type(item.badges) = "roArray" then badges = item.badges
        out.Push({ addon: Str_Of(item.addon), name: Left(name, 90), desc: Left(desc, 140), badges: badges })
    end for
    return out
end function

function sourceLabels() as object
    labels = []
    for each item in m.ctx.streams
        label = Str_Of(item.addon)
        first = Str_OneLine(item.name)
        if first <> "" and first <> label then label = label + "  ·  " + first
        detail = Str_FirstLine(item.desc)
        if detail <> "" then label = label + "  ·  " + detail
        if label = "" then label = Str_Of(item.label)
        labels.Push(Left(label, 110))
    end for
    return labels
end function

sub playStream(index as integer, startAt as integer)
    streams = m.ctx.streams
    if streams = invalid or index < 0 or index >= streams.Count() then return
    s = streams[index]
    m.ctx.isTs = false
    m.ctx.sourceIndex = index
    m.ctx.playingUrl = s.url
    m.ctx.playingStream = s
    m.ctx.savedLink = false
    Dbg_Log("play " + Str_Of(m.ctx.kind) + " " + Str_Of(m.ctx.videoId) + " · " + Str_Of(s.addon) + " · " + Stream_Host(Str_Of(s.url)) + " · " + Str_Of(s.filename))
    Subs_ForStream(s)
    m.ctx.hint = Stream_Format(Str_Of(s.filename))
    m.ctx.attempts = Stream_Attempts(s.url)
    m.ctx.attempt = 0
    m.ctx.retriedDrop = false
    m.ctx.resumeMode = ""
    resume = startAt
    if resume = 0 and ToInt(m.ctx.cwAt, 0) > 0 then resume = ToInt(m.ctx.cwAt, 0)
    m.ctx.cwAt = 0
    if resume = 0 and not m.ctx.fromStart then resume = St_ResumeFor(m.ctx.videoId)
    m.ctx.startAt = resume
    m.lastSaved = resume
    showPlayer(index)
    if type(s.debrid) = "roAssociativeArray"
        m.ctx.attempts = []
        m.probeTask = CreateObject("roSGNode", "ProbeTask")
        m.probeTask.url = ""
        m.probeTask.debrid = s.debrid
        m.probeTask.observeField("result", "onProbeResult")
        m.probeTask.control = "RUN"
        return
    end if
    if Probe_Needed(s.url) or Hlsp_Needed(s.url) then Load_Status(L("Revisando el enlace..."))
    if Probe_Needed(s.url)
        m.probeTask = CreateObject("roSGNode", "ProbeTask")
        m.probeTask.url = s.url
        if type(s.headers) = "roArray" then m.probeTask.headers = s.headers
        m.probeTask.observeField("result", "onProbeResult")
        m.probeTask.control = "RUN"
        return
    end if
    if Hlsp_Needed(s.url)
        m.probeTask = CreateObject("roSGNode", "ProbeTask")
        m.probeTask.mode = "hls"
        m.probeTask.url = s.url
        m.probeTask.headers = Stream_Heads(s, s.url)
        m.probeTask.observeField("result", "onProbeResult")
        m.probeTask.control = "RUN"
        return
    end if
    Play_Begin()
end sub

function Probe_Needed(url as string) as boolean
    if Stream_Format(url) <> "" then return false
    lowered = LCase(url)
    if Left(lowered, 4) <> "http" then return false
    if Instr(1, lowered, "/live/") > 0 then return false
    return true
end function

sub onProbeResult(event as object)
    m.lastAct = "onProbeResult"
    task = event.getRoSGNode()
    if m.probeTask = invalid or not task.isSameNode(m.probeTask) then return
    m.probeTask = invalid
    s = m.ctx.playingStream
    if s = invalid or not m.player.visible then return
    r = task.result
    src = s.url
    if r <> invalid and Bool_Of(r.failed, false)
        if not nextAttempt(0) then Play_Fail(0, Str_Of(r.error), type(s.debrid) = "roAssociativeArray")
        return
    end if
    if r <> invalid and Str_Of(r.url) <> ""
        src = r.url
        m.ctx.attempts = Stream_Attempts(src, Stream_Format(Str_Of(r.file)))
    end if
    if Stream_Format(src) = ""
        fmt = ""
        if r <> invalid then fmt = Str_Of(r.fmt)
        if fmt = "" and (r = invalid or ToInt(r.code, 0) = 0 or ToInt(r.code, 0) >= 400) then fmt = Str_Of(m.ctx.hint)
        if fmt <> "" then m.ctx.attempts = Stream_Attempts(src, fmt)
    end if
    Load_Status(L("Abriendo el video..."))
    if m.server <> invalid and r <> invalid and Bool_Of(r.disguised, false)
        m.server.hlsp = { headers: Stream_Heads(s, src) }
        wrapped = [{ url: "http://127.0.0.1:8888/hlsp/p?u=" + CreateObject("roUrlTransfer").Escape(src), fmt: "hls" }]
        wrapped.Append(m.ctx.attempts)
        m.ctx.attempts = wrapped
    end if
    m.ctx.isTs = r <> invalid and Bool_Of(r.ts, false)
    Pipe_Stop()
    if m.server <> invalid and r <> invalid and Bool_Of(r.ts, false) and Bool_Of(r.ranges, false) and r.size > 1000000
        if Pipe_Start(src, r.size) then return
        m.server.hls = { url: src, size: r.size, duration: Probe_Duration() }
        m.hlsSerial = ToInt(m.hlsSerial, 0) + 1
        wrapped = [{ url: "http://127.0.0.1:8888/hls.m3u8?v=" + m.hlsSerial.ToStr(), fmt: "hls" }]
        wrapped.Append(m.ctx.attempts)
        m.ctx.attempts = wrapped
    end if
    Play_Begin()
end sub

function Probe_Duration() as integer
    meta = invalid
    if m.metaCache <> invalid then meta = m.metaCache[m.ctx.metaId]
    if meta = invalid then return 0
    vid = Str_Of(m.ctx.videoId)
    if vid <> "" and type(meta.videos) = "roArray"
        for each v in meta.videos
            if type(v) = "roAssociativeArray" and Str_Of(v.id) = vid and ToInt(v.runtime, 0) > 0 then return ToInt(v.runtime, 0) * 60
        end for
    end if
    minutes = Val(Str_Any(meta.runtime))
    if minutes > 0 then return Int(minutes) * 60
    return 0
end function

sub Play_Begin()
    if ToInt(m.ctx.attempt, 0) = 0 and m.ctx.playingStream <> invalid and m.ctx.pipe = invalid then m.ctx.attempts = Fmt_Prefer(m.ctx.attempts, Str_Of(m.ctx.playingStream.url))
    if m.subtitleTask <> invalid and not Bool_Of(m.ctx.subsWaited, false)
        m.ctx.waitingSubs = true
        m.subsWait.control = "stop"
        m.subsWait.control = "start"
        return
    end if
    launchAttempt()
end sub

function Stream_Host(url as string) as string
    at = Instr(1, url, "//")
    if at = 0 then return ""
    rest = Mid(url, at + 2)
    cut = Instr(1, rest, "/")
    if cut > 0 then rest = Left(rest, cut - 1)
    cut = Instr(1, rest, "@")
    if cut > 0 then rest = Mid(rest, cut + 1)
    return rest
end function

sub Subs_ForStream(s as object)
    parts = []
    if Str_Of(s.videoHash) <> "" then parts.Push("videoHash=" + Str_Of(s.videoHash).EncodeUriComponent())
    if Str_Of(s.videoSize) <> "" then parts.Push("videoSize=" + Str_Of(s.videoSize))
    if Str_Of(s.filename) <> "" then parts.Push("filename=" + Str_Of(s.filename).EncodeUriComponent())
    extra = parts.Join("&")
    if extra = "" or extra = Str_Of(m.ctx.subsExtra) or type(m.ctx.subsIds) <> "roArray" then return
    m.ctx.subsExtra = extra
    m.ctx.subsBetter = false
    task = CreateObject("roSGNode", "SubtitleTask")
    task.manifests = m.manifests
    task.kind = m.ctx.kind
    task.videoIds = m.ctx.subsIds
    task.originalLang = Str_Of(m.ctx.originalLang)
    task.tag = Str_Of(m.ctx.videoId)
    task.extra = extra
    task.observeField("subs", "onSubsLoaded")
    task.control = "RUN"
    m.subtitleTask = task
    m.ctx.subsWaited = false
end sub

sub onSubsWait()
    m.lastAct = "onSubsWait"
    if m.ctx = invalid then return
    m.ctx.subsWaited = true
    if Bool_Of(m.ctx.waitingSubs, false)
        m.ctx.waitingSubs = false
        if m.player.visible then launchAttempt()
    end if
end sub

sub showPlayer(index as integer)
    Poster_Stop()
    metaLine = m.ctx.metaLine
    title = m.ctx.title
    description = m.ctx.description
    if m.ctx.episodeLabel <> ""
        metaLine = m.ctx.episodeLabel
        if m.ctx.episodeMeta <> invalid and m.ctx.episodeMeta.overview <> "" then description = m.ctx.episodeMeta.overview
    end if
    m.player.partyEnabled = true
    m.player.extraSubs = currentExternalSubs()
    m.player.loadDetails = Bool_Of(St_Pref("loadDetails"), true)
    m.player.info = {
        title: title
        logo: Logo_Local(m.ctx.logo)
        metaLine: metaLine
        description: description
        background: m.ctx.background
        isSeries: isSeries()
        audioLang: Str_Of(St_Pref("audioLang"))
        audioLang2: Str_Of(St_Pref("audioLang2"))
        subLang: Str_Of(St_Pref("subLang"))
        subLang2: Str_Of(St_Pref("subLang2"))
        forcedSubs: Bool_Of(St_Pref("forcedSubs"), false)
        originalLang: Str_Of(m.ctx.originalLang)
        videoId: Str_Of(m.ctx.videoId)
        uiLang: Lang_UiCode()
        subDelayMs: St_SubDelay(Str_Of(m.ctx.videoId))
        pauseOverlay: Bool_Of(St_Pref("pauseOverlay"), true)
        clock: Bool_Of(St_Pref("clock"), true)
        resumeAt: ToInt(m.ctx.startAt, 0)
        skip: Bool_Of(St_Pref("skipIntro"), true)
        autoSkip: Extras_AutoSkip()
        nextMode: Str_Of(St_Pref("nextMode"))
        nextPct: ToInt(St_Pref("nextPct"), 99)
        nextMin: ToInt(St_Pref("nextMin"), 2)
        autoNext: Bool_Of(St_Pref("autoNext"), true)
        postPlay: Bool_Of(St_Pref("postPlay"), true)
        postPct: ToInt(St_Pref("postPct"), 96)
        stats: Bool_Of(St_Pref("playerStats"), false)
        stripSdh: Bool_Of(St_Pref("stripSdh"), false)
        onlyPreferred: Bool_Of(St_Pref("onlyPrefSubs"), false)
        customSubs: Bool_Of(St_Pref("customSubs"), true)
        badges: Player_Badges()
        subStyle: { size: Str_Of(St_Pref("subSize")), color: Str_Of(St_Pref("subColor")), bg: Str_Of(St_Pref("subBg")), bold: Bool_Of(St_Pref("subBold"), false), edge: Str_Of(St_Pref("subEdge")), offset: ToInt(St_Pref("subOffset"), 0) }
    }
    Extras_Start()
    m.player.sources = sourceLabels()
    m.player.sourceCards = sourceCards()
    m.player.sourceIndex = index
    video = m.playerVideo
    if m.player.visible then video.control = "stop"
    m.scrobbleState = ""
    m.list.visible = false
    m.player.visible = true
    m.player.active = true
    if m.sheet.visible or m.top.dialog <> invalid
        focusCurrent()
    else
        m.player.setFocus(true)
    end if
end sub

function Player_Badges() as object
    s = m.ctx.playingStream
    if type(s) = "roAssociativeArray" and type(s.badges) = "roArray" then return s.badges
    return []
end function

function Logo_Local(url as string) as string
    if url = "" or m.hero = invalid then return url
    found = m.hero.callFunc("Hero_Local", url)
    if IsStr(found) and found <> "" then return found
    return url
end function

sub Subs_FromPool()
    cur = m.ctx.playingStream
    if type(cur) <> "roAssociativeArray" or type(m.ctx.pool) <> "roArray" then return
    if type(cur.subtitles) = "roArray" and cur.subtitles.Count() > 0 then return
    for each s in m.ctx.pool
        if Str_Of(s.url) = Str_Of(cur.url) and type(s.subtitles) = "roArray" and s.subtitles.Count() > 0
            cur.subtitles = s.subtitles
            m.ctx.playingStream = cur
            if m.player.visible then m.player.extraSubs = currentExternalSubs()
            return
        end if
    end for
end sub

function currentExternalSubs() as object
    out = []
    byUrl = {}
    if m.ctx <> invalid and type(m.ctx.playingStream) = "roAssociativeArray" and type(m.ctx.playingStream.subtitles) = "roArray"
        for each entry in m.ctx.playingStream.subtitles
            if type(entry) = "roAssociativeArray" and Str_Of(entry.url) <> ""
                key = Sub_UrlKey(entry.url)
                if byUrl.DoesExist(key)
                    Sub_MergeInto(byUrl[key], entry)
                else
                    copy = {}
                    for each k in entry
                        copy[k] = entry[k]
                    end for
                    byUrl[key] = copy
                    out.Push(copy)
                end if
            end if
        end for
    end if
    if m.ctx <> invalid and type(m.ctx.subs) = "roArray"
        for each entry in m.ctx.subs
            if type(entry) = "roAssociativeArray" and Str_Of(entry.url) <> ""
                key = Sub_UrlKey(entry.url)
                if byUrl.DoesExist(key)
                    Sub_MergeInto(byUrl[key], entry)
                else
                    copy = {}
                    for each k in entry
                        copy[k] = entry[k]
                    end for
                    byUrl[key] = copy
                    out.Push(copy)
                end if
            end if
        end for
    end if
    return out
end function

function subtitleTracks() as object
    tracks = []
    all = currentExternalSubs()
    seen = {}
    for each pass in [0, 1]
        for each subItem in all
            if tracks.Count() >= 48 then exit for
            fmt = UCase(Str_Of(subItem.format))
            isNativeOnly = (fmt = "ASS" or fmt = "SSA")
            if (pass = 0 and isNativeOnly) or (pass = 1 and not isNativeOnly)
                key = Sub_UrlKey(Str_Of(subItem.url))
                if key <> "" and not seen.DoesExist(key)
                    seen[key] = true
                    tracks.Push({ Language: subItem.lang, TrackName: subItem.url, Description: subItem.label })
                end if
            end if
        end for
        if tracks.Count() >= 48 then exit for
    end for
    return tracks
end function

sub launchAttempt()
    s = m.ctx.playingStream
    if s = invalid then return
    attempts = m.ctx.attempts
    if type(attempts) <> "roArray" or attempts.Count() = 0 then attempts = [{ url: s.url, fmt: "" }]
    attempt = attempts[ToInt(m.ctx.attempt, 0)]
    content = CreateObject("roSGNode", "ContentNode")
    content.url = attempt.url
    content.title = m.ctx.title
    if attempt.fmt <> "" then content.streamFormat = attempt.fmt
    heads = Stream_Heads(s, attempt.url)
    if heads.Count() > 0 then content.HttpHeaders = heads
    if LCase(Left(attempt.url, 6)) = "https:"
        content.HttpSendClientCertificates = true
        content.HttpCertificatesFile = "common:/certs/ca-bundle.crt"
    end if
    tracks = subtitleTracks()
    if tracks.Count() > 0 then content.SubtitleTracks = tracks
    m.ctx.loadedSubs = tracks.Count()
    resume = ToInt(m.ctx.startAt, 0)
    if Bool_Of(attempt.pipe, false) and m.ctx.pipe <> invalid
        at = resume
        if Str_Of(m.ctx.resumeMode) = "zero" then at = 0
        m.ctx.pipe.gen = ToInt(m.ctx.pipe.gen, 0) + 1
        content.url = "http://127.0.0.1:" + m.ctx.pipe.port.ToStr() + "/v.ts?t=" + at.ToStr() + "&g=" + m.ctx.pipe.gen.ToStr()
        content.streamFormat = "ts"
        m.player.pipe = true
        m.player.pipeBase = at * 1.0
    else
        m.player.pipe = false
        m.player.pipeBase = 0.0
        if resume > 0 and Str_Of(m.ctx.resumeMode) = "" then content.PlayStart = resume
    end if
    video = m.playerVideo
    video.control = "stop"
    video.EnableCookies()
    video.SetCertificatesFile("common:/certs/ca-bundle.crt")
    video.content = content
    video.control = "play"
    m.ctx.launchedAt = CreateObject("roTimespan")
    if m.stallTimer = invalid
        m.stallTimer = CreateObject("roSGNode", "Timer")
        m.stallTimer.repeat = false
        m.stallTimer.observeField("fire", "onStallTimer")
    end if
    m.stallTimer.duration = 20
    if Bool_Of(St_Pref("sourceFailover"), false) then m.stallTimer.duration = 14
    m.stallTimer.control = "stop"
    m.stallTimer.control = "start"
    m.ctx.stallChecks = 0
    m.ctx.stallPct = -1
    lowered = LCase(s.url)
    q = Instr(1, lowered, "?")
    if q > 0 then lowered = Left(lowered, q - 1)
    m.player.altAudio = attempt.fmt = "hls" and Right(lowered, 3) = ".ts"
    m.player.tsSource = Bool_Of(m.ctx.isTs, false) or Right(lowered, 3) = ".ts"
end sub

sub Alt_Audio(position as integer)
    s = m.ctx.playingStream
    if s = invalid then return
    attempts = m.ctx.attempts
    target = -1
    for i = 0 to attempts.Count() - 1
        if attempts[i].url = s.url and attempts[i].fmt = "" then target = i
    end for
    if target < 0
        attempts.Push({ url: s.url, fmt: "" })
        target = attempts.Count() - 1
        m.ctx.attempts = attempts
    end if
    m.ctx.altFrom = ToInt(m.ctx.attempt, 0)
    m.ctx.attempt = target
    if position > 5 then m.ctx.startAt = position
    refreshResume()
    launchAttempt()
end sub

function Alt_Restore(position as integer) as boolean
    if m.ctx.altFrom = invalid then return false
    m.ctx.attempt = m.ctx.altFrom
    m.ctx.altFrom = invalid
    if position > 5 then m.ctx.startAt = position
    refreshResume()
    launchAttempt()
    Toast_Show(L("Roku no pudo abrir el enlace original. Se volvió a la versión que sí funciona."))
    return true
end function

function Resume_Retry(position as integer) as boolean
    startAt = ToInt(m.ctx.startAt, 0)
    if startAt <= 0 or position - startAt >= 15 then return false
    mode = Str_Of(m.ctx.resumeMode)
    if mode = ""
        m.ctx.resumeMode = "seek"
    else if mode = "seek"
        m.ctx.resumeMode = "zero"
        m.ctx.startAt = 0
        Toast_Show(L("Este enlace no permitió continuar desde donde ibas, así que empezó desde el principio."))
    else
        return false
    end if
    refreshResume()
    launchAttempt()
    return true
end function

function nextAttempt(position as integer) as boolean
    attempts = m.ctx.attempts
    if type(attempts) <> "roArray" then return false
    nxt = ToInt(m.ctx.attempt, 0) + 1
    if nxt >= attempts.Count() then return false
    m.ctx.attempt = nxt
    if position > 10 then m.ctx.startAt = position
    refreshResume()
    Load_Note(L("Probando otra forma de abrir el enlace...") + chr(10) + L("Forma {n} de {t}").Replace("{n}", (nxt + 1).ToStr()).Replace("{t}", attempts.Count().ToStr()) + ": " + Switch_Name(attempts[nxt]))
    launchAttempt()
    return true
end function

sub refreshResume()
    if m.player = invalid then return
    m.player.resumeOverride = { resumeAt: ToInt(m.ctx.startAt, 0) }
end sub

sub reloadWithSubtitle(url as string, position as integer)
    if m.ctx.playingStream = invalid then return
    m.ctx.startAt = position
    if m.player <> invalid
        m.player.resumeOverride = { resumeAt: position, subUrl: url }
    end if
    launchAttempt()
end sub

function Play_IsUnsupportedFormat(code as dynamic, message as string, detail = "" as string) as boolean
    if ToInt(code, 0) = -5 then return true
    combined = (message + " " + detail).Trim()
    if combined = "" then return false
    re = CreateObject("roRegex", "unsupported\s+video\s+format|\bhevc\b|h\.?265|23008-2|\bav1\b|\bvp9\b", "i")
    if re = invalid then return false
    return re.IsMatch(combined)
end function

function playbackFailureText(message as string, detail = "" as string) as string
    s = m.ctx.playingStream
    text = L("Este enlace no funcionó en Roku (") + message + L("). Prueba con otra fuente de la lista.")
    if s <> invalid and not Device_Can4K()
        re = CreateObject("roRegex", "2160|\b4k\b|\buhd\b", "i")
        if re.IsMatch(Stream_SearchText(s)) then text = L("Este enlace es 4K y tu Roku o tu TV no está en modo 4K. Elige una fuente 1080p o menor.")
    end if
    hevcRe = CreateObject("roRegex", "\b(x265|hevc|h\.?265|10bit|10-bit|hdr|hdr10|23008-2)\b", "i")
    if s <> invalid and not Device_CanHevc()
        if hevcRe.IsMatch(Stream_SearchText(s)) then text = L("Este enlace es HEVC (x265) y tu Roku no puede reproducir ese formato. Elige una fuente x264 o H.264.")
    end if
    if Play_IsUnsupportedFormat(0, message, detail)
        if hevcRe.IsMatch(message + " " + detail)
            text = L("Este enlace es HEVC (x265) y tu Roku no puede reproducir ese formato. Elige una fuente x264 o H.264.")
        else if not Device_CanHevc()
            text = L("Formato de video no compatible en este Roku. Elige una fuente H.264 / x264.")
        end if
    end if
    return text
end function

sub rememberStream()
    if Bool_Of(m.ctx.savedLink, false) or Bool_Of(m.ctx.cloud, false) then return
    s = m.ctx.playingStream
    if s = invalid then return
    m.ctx.savedLink = true
    Fmt_Remember(Str_Of(s.url))
    if s.url <> ""
        St_SaveLink("v:" + m.ctx.videoId, { stream: { url: s.url, headers: s.headers, name: s.name, desc: s.desc, addon: s.addon, logo: s.logo, binge: s.binge, chips: s.chips, badges: [], label: s.label, order: -1, debrid: s.debrid } })
    end if
    if Str_Of(s.binge) <> "" and isSeries() then St_SaveLink("b:" + m.ctx.metaId, { binge: s.binge })
end sub

sub onPlayerEvent()
    m.lastAct = "onPlayerEvent"
    try
        Player_Event()
    catch e
        print "PLAYBACK ERROR "; Err_Text(e)
        ev = m.player.event
        if ev <> invalid and Str_Of(ev.type) = "close" and m.player.visible
            m.player.active = false
            m.player.visible = false
            focusCurrent()
        end if
        if not m.player.visible then showMessage(L("Error del reproductor"), Err_Text(e))
    end try
end sub

sub Player_Event()
    ev = m.player.event
    if ev = invalid then return
    kind = Str_Of(ev.type)
    if kind = "close"
        closePlayer(true)
    else if kind = "crash"
        closePlayer(false)
        showMessage(L("Error del reproductor"), Str_Of(ev.message))
    else if kind = "control"
        Party_Publish(Bool_Of(ev.paused, false), 0.0 + ev.position)
    else if kind = "party"
        Party_Menu()
    else if kind = "switch"
        Switch_Attempt(ToInt(ev.position, 0))
    else if kind = "source"
        saveProgress()
        playStream(ToInt(ev.index, 0), ToInt(ev.position, 0))
    else if kind = "nextAuto"
        Next_Auto()
    else if kind = "nextNow" and Bool_Of(m.ctx.cloud, false)
        m.autoCount = 0
        Cloud_Next()
    else if kind = "nextNow"
        m.autoCount = 0
        nxt = nextEpisode()
        if nxt <> invalid
            saveProgress()
            playNext(nxt)
        end if
    else if kind = "prefetchNext"
        Next_Prefetch()
    else if kind = "stillYes"
        m.autoCount = 0
        nxt = nextEpisode()
        if nxt <> invalid
            saveProgress()
            playNext(nxt)
        else
            closePlayer(true)
        end if
    else if kind = "stillNo"
        m.autoCount = 0
        closePlayer(true)
    else if kind = "recPick"
        closePlayer(true)
        if m.streamsOpen then closeStreams(false)
        item = CreateObject("roSGNode", "ContentNode")
        item.title = Str_Of(ev.name)
        item.HDPosterUrl = Str_Of(ev.poster)
        item.addFields({ itemType: Str_Of(ev.kind), metaId: Str_Of(ev.id), videoId: "", background: Str_Of(ev.background), metaLine: "", episodeLabel: "", progress: 0.0, logo: "", rating: "", fallback: "", portrait: Str_Of(ev.poster) })
        if m.detailsOpen then closeDetails(false)
        openDetails(item)
        if ev.play = true then runDetailAction("play")
    else if kind = "altAudio"
        Alt_Audio(ToInt(ev.position, 0))
    else if kind = "pipeSeek"
        m.ctx.startAt = ToInt(ev.position, 0)
        m.ctx.resumeMode = ""
        launchAttempt()
    else if kind = "pipeAudio"
        if m.pipeTask <> invalid and m.ctx.pipe <> invalid
            m.pipeTask.audio = ToInt(ev.index, 0)
            m.ctx.pipe.audio = ToInt(ev.index, 0)
            m.player.pipeAudio = ToInt(ev.index, 0)
            m.ctx.startAt = ToInt(ev.position, 0)
            m.ctx.resumeMode = ""
            launchAttempt()
        end if
    else if kind = "reseek"
        m.ctx.startAt = ToInt(ev.position, 0)
        m.ctx.resumeMode = ""
        refreshResume()
        launchAttempt()
    else if kind = "subsReload"
        reloadWithSubtitle(Str_Of(ev.url), ToInt(ev.position, 0))
    else if kind = "subError"
        Toast_Show(Str_Of(ev.message))
    else if kind = "subDelay"
        vid = Str_Of(ev.videoId)
        if vid = "" and m.ctx <> invalid then vid = Str_Of(m.ctx.videoId)
        St_SaveSubDelay(vid, ToInt(ev.delayMs, 0))
    else if kind = "subStyle"
        allowed = { subSize: true, subColor: true, subBg: true, subBold: true, subEdge: true, subOffset: true }
        prefKey = Str_Of(ev.key)
        if allowed.DoesExist(prefKey) then St_SetPref(prefKey, ev.value)
    else if kind = "finished" and not playbackEnded(ToInt(ev.position, 0), ToInt(ev.duration, 0))
        position = ToInt(ev.position, 0)
        if position < 10 and Bool_Of(m.ctx.reusedPlay, false)
            fallbackFromReuse()
        else if Resume_Retry(position)
        else if position > 30 and not Bool_Of(m.ctx.retriedDrop, false)
            m.ctx.retriedDrop = true
            m.ctx.startAt = position
            refreshResume()
            launchAttempt()
        else if Alt_Restore(ToInt(m.ctx.startAt, 0))
        else if position < 10 and Bool_Of(m.ctx.reusedPlay, false)
            fallbackFromReuse()
        else if not nextAttempt(position)
            saveProgress()
            Play_Fail(position, playbackFailureText(L("la conexión se cortó")))
        end if
    else if kind = "finished"
        St_RemoveProgress(m.ctx.metaId)
        Watched_Finish()
        NextUp_Save()
        scrobble("stop")
        m.scrobbleState = ""
        nxt = nextEpisode()
        if nxt <> invalid and Bool_Of(St_Pref("autoNext"), true)
            Next_Auto()
        else
            closePlayer(false)
        end if
    else if kind = "error"
        position = Int(Play_Pos())
        errMsg = Str_Of(ev.message)
        errDetail = Str_Of(ev.detail)
        unsupported = Play_IsUnsupportedFormat(ev.code, errMsg, errDetail)
        if Alt_Restore(ToInt(m.ctx.startAt, 0))
        else if position < 10 and Bool_Of(m.ctx.reusedPlay, false)
            fallbackFromReuse()
        else if unsupported
            if position > 10 then saveProgress()
            Play_Fail(position, playbackFailureText(errMsg, errDetail), false, true)
        else if not nextAttempt(position)
            if position > 10 then saveProgress()
            Play_Fail(position, playbackFailureText(errMsg, errDetail))
        end if
    else if kind = "next"
        m.autoCount = 0
        nxt = nextEpisode()
        if nxt = invalid
            showMessage(L("Fin de la serie"), L("Este es el último episodio disponible."))
        else
            saveProgress()
            playNext(nxt)
        end if
    else if kind = "episodes" and ev.inPlayer = true and isSeries()
        if m.details.extra = invalid or type(m.details.extra.seasons) <> "roArray" or m.details.extra.seasons.Count() = 0 then Details_Extra()
        m.player.episodes = { seasons: m.details.extra.seasons, current: Str_Of(m.ctx.videoId) }
    else if kind = "pickEpisode"
        saveProgress()
        m.autoCount = 0
        m.ctx.bingePrefer = ""
        if m.ctx.playingStream <> invalid then m.ctx.bingePrefer = Str_Of(m.ctx.playingStream.binge)
        m.ctx.nextAuto = true
        m.ctx.fromStart = false
        if m.streamsOpen then closeStreams(false)
        pickEpisodeById(Str_Of(ev.id))
    else if kind = "episodes"
        closePlayer(true)
        if m.streamsOpen then closeStreams(false)
        if m.stack.Count() > 0
            renderMenu(m.stack.Peek().focus)
        else
            openEpisodes()
        end if
    end if
end sub

function Extras_AutoSkip() as object
    out = []
    for each pair in [["autoSkipIntro", "intro"], ["autoSkipRecap", "recap"], ["autoSkipOutro", "outro"], ["autoSkipCredits", "credits"]]
        if Bool_Of(St_Pref(pair[0]), false) then out.Push(pair[1])
    end for
    return out
end function

sub Extras_Start()
    if Bool_Of(m.ctx.cloud, false)
        m.player.nextInfo = Cloud_NextInfo()
        m.player.segments = []
        m.player.parental = []
        m.player.recs = []
        return
    end if
    key = Str_Of(m.ctx.videoId)
    if key = Str_Of(m.extrasFor) and m.extrasData <> invalid and Bool_Of(m.extrasData.skipDone, false)
        m.player.nextInfo = m.extrasData.nextEp
        m.player.segments = m.extrasData.segments
        m.player.recs = m.extrasData.recs
        if type(m.extrasData.parental) = "roArray" then m.player.parental = m.extrasData.parental
        return
    end if
    m.extrasFor = key
    m.player.segments = []
    m.player.parental = []
    m.player.recs = []
    nxt = nextEpisode()
    info = {}
    if nxt <> invalid
        v = nxt.video
        code = L("T") + ToInt(v.season, 0).ToStr() + " E" + ToInt(v.episode, 0).ToStr()
        info = { code: code, title: episodeTitle(v), thumb: Str_Of(v.thumbnail) }
    end if
    m.player.nextInfo = info
    m.extrasData = { nextEp: info, segments: [], recs: [] }
    imdb = Str_Of(m.ctx.imdb)
    id = Str_Of(m.ctx.metaId)
    params = { tag: key, imdb: imdb, movie: not isSeries(), season: ToInt(m.ctx.epSeason, -1), episode: ToInt(m.ctx.epEpisode, -1) }
    if Left(id, 4) = "mal:" then params.mal = id.Split(":")[1]
    if Left(id, 6) = "kitsu:" then params.kitsu = id.Split(":")[1]
    if Left(key, 6) = "kitsu:" and params.episode < 0
        parts = key.Split(":")
        if parts.Count() >= 3 then params.episode = parts[parts.Count() - 1].ToInt()
    end if
    if Bool_Of(St_Pref("skipIntro"), true) or Extras_AutoSkip().Count() > 0 then Extras_Run("skip", params)
    if Bool_Of(St_Pref("parentalGuide"), true) and Left(imdb, 2) = "tt" then Extras_Run("parental", { tag: key, imdb: imdb })
    if Bool_Of(St_Pref("postPlay"), true) and nxt = invalid
        tmdb = ""
        if Left(id, 5) = "tmdb:" then tmdb = id.Split(":")[1]
        Extras_Run("recs", { tag: key, imdb: imdb, tmdb: tmdb, series: isSeries() })
    end if
end sub

sub Extras_Run(mode as string, params as object)
    task = CreateObject("roSGNode", "PlayerDataTask")
    task.mode = mode
    task.params = params
    task.observeField("result", "onExtrasResult")
    task.control = "RUN"
    if m.extrasTasks = invalid then m.extrasTasks = []
    m.extrasTasks.Push(task)
end sub

sub onExtrasResult(event as object)
    m.lastAct = "onExtrasResult"
    task = event.getRoSGNode()
    r = task.result
    if m.extrasTasks <> invalid
        kept = []
        for each t in m.extrasTasks
            if not t.isSameNode(task) then kept.Push(t)
        end for
        m.extrasTasks = kept
    end if
    if r = invalid or Str_Of(r.tag) <> Str_Of(m.extrasFor) or m.extrasData = invalid then return
    live = m.player.visible
    if r.mode = "skip" and type(r.segments) = "roArray"
        m.extrasData.segments = r.segments
        m.extrasData.skipDone = true
        if live then m.player.segments = r.segments
    end if
    if r.mode = "parental" and type(r.items) = "roArray"
        m.extrasData.parental = r.items
        if live then m.player.parental = r.items
    end if
    if r.mode = "recs" and type(r.items) = "roArray"
        m.extrasData.recs = r.items
        if live then m.player.recs = r.items
    end if
end sub

sub Next_Auto()
    if Bool_Of(m.ctx.cloud, false)
        if Cloud_NextInfo().Count() = 0
            closePlayer(true)
            return
        end if
        m.autoCount = ToInt(m.autoCount, 0) + 1
        if Bool_Of(St_Pref("stillWatching"), true) and m.autoCount >= ToInt(St_Pref("stillCount"), 3)
            m.player.stillWatching = true
            return
        end if
        Cloud_Next()
        return
    end if
    nxt = nextEpisode()
    if nxt = invalid
        closePlayer(false)
        return
    end if
    m.autoCount = ToInt(m.autoCount, 0) + 1
    limit = ToInt(St_Pref("stillCount"), 3)
    if Bool_Of(St_Pref("stillWatching"), true) and m.autoCount >= limit
        m.player.stillWatching = true
        return
    end if
    saveProgress()
    playNext(nxt)
end sub

sub Next_Prefetch()
    if not Bool_Of(St_Pref("preloadNext"), false) then return
    nxt = nextEpisode()
    if nxt = invalid then return
    v = nxt.video
    ids = [v.id]
    s = ToInt(v.season, -1)
    e = ToInt(v.episode, -1)
    if m.ctx.imdb <> "" and s >= 0 and e >= 0 then ids.Push(m.ctx.imdb + ":" + s.ToStr() + ":" + e.ToStr())
    task = CreateObject("roSGNode", "StreamTask")
    task.manifests = m.manifests
    task.kind = m.ctx.kind
    task.videoIds = Addon_UniqueIds(ids)
    task.title = Str_Of(m.ctx.title)
    task.control = "RUN"
    m.prefetch = { videoId: v.id, task: task }
end sub

sub playNext(nxt as object)
    m.ctx.bingePrefer = ""
    if m.ctx.playingStream <> invalid then m.ctx.bingePrefer = Str_Of(m.ctx.playingStream.binge)
    m.ctx.nextAuto = true
    m.ctx.fromStart = true
    if m.streamsOpen then closeStreams(false)
    pickEpisodeVideo(nxt.season, nxt.video)
end sub

sub onPlayerVideoState()
    m.lastAct = "onPlayerVideoState"
    if not m.player.visible then return
    state = m.playerVideo.state
    if state = "playing"
        rememberStream()
        m.ctx.reusedPlay = false
        m.ctx.altFrom = invalid
    end if
    Party_OnVideoState(state)
    if state = "playing" then Party_OnPlaying()
    if state = "playing" and m.scrobbleState <> "playing"
        m.scrobbleState = "playing"
        scrobble("start")
    else if state = "paused" and m.scrobbleState = "playing"
        saveProgress()
        m.scrobbleState = "paused"
        scrobble("pause")
    end if
end sub

sub scrobble(action as string)
    integ = St_Integrations()
    if integ.traktToken = "" and integ.simklToken = "" and Str_Of(integ.mdbAccess) = "" and Str_Of(integ.mdbRefresh) = "" then return
    if m.ctx.imdb = "" then return
    video = m.playerVideo
    progress = 0.0
    if Play_Dur() > 0 then progress = Play_Pos() * 100.0 / Play_Dur()
    task = CreateObject("roSGNode", "AccountTask")
    task.mode = "scrobble"
    task.params = { action: action, imdb: m.ctx.imdb, isShow: isSeries(), season: ToInt(m.ctx.epSeason, -1), episode: ToInt(m.ctx.epEpisode, -1), progress: progress }
    task.control = "RUN"
    m.scrobbleTask = task
end sub

sub onPlayerPosition()
    m.lastAct = "onPlayerPosition"
    if not m.player.visible then return
    current = Int(Play_Pos())
    if Abs(current - m.lastSaved) >= 10 then saveProgress()
end sub

sub saveProgress()
    pt = CreateObject("roTimespan")
    m.lastAct = "saveProgress"
    saveProgress_Run()
    Perf_Log("saveProgress", pt)
end sub

sub saveProgress_Run()
    current = Int(Play_Pos())
    total = Int(Play_Dur())
    m.lastSaved = current
    if Bool_Of(m.ctx.cloud, false)
        Cloud_SaveSpot(Str_Of(m.ctx.videoId), current, total)
        return
    end if
    if not m.prefs.continueWatching or current < 10 then return
    kind = LCase(Str_Of(m.ctx.kind))
    if kind = "tv" or kind = "channel" or kind = "channels" or kind = "events" or kind = "live" then return
    if total > 0 and current > total * 0.95
        St_RemoveProgress(m.ctx.metaId)
        Watched_Finish()
        NextUp_Save()
        return
    end if
    St_SaveProgress({
        metaId: m.ctx.metaId
        videoId: m.ctx.videoId
        kind: m.ctx.kind
        title: m.ctx.title
        poster: m.ctx.poster
        background: m.ctx.background
        episode: m.ctx.episodeLabel
        thumb: progressThumb()
        altIds: m.ctx.videoIds
        position: current
        duration: total
    })
end sub

sub NextUp_Save()
    if Bool_Of(m.ctx.nextUpSaved, false) or not isSeries() then return
    if not m.prefs.continueWatching then return
    m.ctx.nextUpSaved = true
    nxt = NextUp_Pick()
    if nxt = invalid then return
    v = nxt.video
    released = Left(Str_Of(v.released), 10)
    if Cw_Upcoming(released, Cw_Today()) and not Bool_Of(St_Pref("cwUnaired"), true) then return
    s = ToInt(v.season, -1)
    e = ToInt(v.episode, -1)
    ids = [Str_Of(v.id)]
    if m.ctx.imdb <> "" and s >= 0 and e >= 0 then ids.Push(m.ctx.imdb + ":" + s.ToStr() + ":" + e.ToStr())
    thumb = Str_Of(v.thumbnail)
    if thumb = "" then thumb = Str_Of(m.ctx.background)
    St_SaveProgress({
        metaId: m.ctx.metaId
        videoId: Str_Of(v.id)
        kind: m.ctx.kind
        title: m.ctx.title
        poster: m.ctx.poster
        background: m.ctx.background
        episode: episodeLabelFor(nxt.season, v)
        thumb: thumb
        altIds: ids
        position: 0
        duration: 0
        nextUp: true
        season: s
        ep: e
        released: released
    })
end sub

function NextUp_Pick() as dynamic
    nxt = nextEpisode()
    if not Bool_Of(St_Pref("cwFurthest"), true) then return nxt
    bs = ToInt(m.ctx.epSeason, -1)
    be = ToInt(m.ctx.epEpisode, -1)
    prefix = m.ctx.metaId + ":"
    for each key in St_Watched()
        if Left(key, Len(prefix)) = prefix
            parts = Mid(key, Len(prefix) + 1).Split(":")
            if parts.Count() = 2
                ws = parts[0].ToInt()
                we = parts[1].ToInt()
                if ws > 0 and (ws > bs or (ws = bs and we > be))
                    bs = ws
                    be = we
                end if
            end if
        end if
    end for
    if bs < 0 then return nxt
    for each season in m.ctx.seasons
        for each v in season.episodes
            vs = ToInt(v.season, -1)
            ve = ToInt(v.episode, -1)
            if vs > 0 and ve > 0 and (vs > bs or (vs = bs and ve > be)) then return { season: season, video: v }
        end for
    end for
    return invalid
end function

sub fallbackFromReuse()
    m.ctx.reusedPlay = false
    m.ctx.reused = invalid
    m.ctx.decided = false
    m.ctx.streams = Streams_CompatOrder(m.ctx.pool)
    if m.ctx.auto.active
        m.playerVideo.control = "stop"
        m.player.active = false
        m.player.visible = false
        showBusy(L("Buscando enlaces..."))
        if not m.ctx.loading
            tryAutoPick(true)
        else
            m.ctx.timerFired = true
        end if
        return
    end if
    m.ctx.decided = true
    openStreams()
    closePlayer(false)
end sub

function playbackEnded(position as integer, duration as integer) as boolean
    if duration <= 0 then return false
    if position >= duration - 90 then return true
    return position >= duration * 0.9
end function

function progressThumb() as string
    if m.ctx.episodeLabel <> "" and m.ctx.episodeMeta <> invalid
        if m.ctx.episodeMeta.thumbnail <> "" then return m.ctx.episodeMeta.thumbnail
    end if
    return Str_Of(m.ctx.background)
end function

sub closePlayer(save as boolean)
    pt = CreateObject("roTimespan")
    m.lastAct = "closePlayer"
    closePlayer_Run(save)
    Perf_Log("closePlayer", pt)
end sub

sub closePlayer_Run(save as boolean)
    try
        Progress_Soon()
        if m.party <> invalid
            m.partyIdle = m.party.mediaKey
            m.partyFollowing = ""
            Party_Status("browsing")
        end if
        if save then saveProgress()
        if m.scrobbleState <> "" then scrobble("stop")
    catch e
        print "CLOSE SAVE ERROR "; Err_Text(e)
    end try
    m.scrobbleState = ""
    m.player.active = false
    m.player.visible = false
    m.player.loadStatus = ""
    Pipe_Stop()
    if m.ctx <> invalid and m.ctx.DoesExist("decided") and not Bool_Of(m.ctx.decided, true)
        m.ctx.decided = true
        m.streamTask = invalid
        m.autoTimer.control = "stop"
    end if
    if m.ctx <> invalid
        m.ctx.fromStart = false
        m.ctx.nextAuto = false
    end if
    try
        if m.detailsOpen then renderDetailButtons()
        if m.streamsOpen
            m.streamsScreen.fromStart = false
            focusCurrent()
        else if m.stack.Count() > 0
            renderMenu(m.stack.Peek().focus)
        else
            focusCurrent()
        end if
    catch e
        print "CLOSE FOCUS ERROR "; Err_Text(e)
        m.stack.Clear()
        m.list.visible = false
        focusCurrent()
    end try
end sub

sub startTrailerLookup(meta as object)
    if not Bool_Of(St_Pref("trailerButton"), true) and not Bool_Of(St_Pref("trailerAutoplay"), false) then return
    task = CreateObject("roSGNode", "TrailerTask")
    task.imdb = Str_Of(m.ctx.imdb)
    task.kind = Str_Of(m.ctx.kind)
    task.localYt = meta.trailerLocal
    task.ytIds = meta.trailerYt
    task.urls = meta.trailerUrls
    task.tag = m.ctx.metaId
    task.observeField("result", "onTrailerFound")
    task.control = "RUN"
    m.trailerTask = task
end sub

sub onTrailerFound(event as object)
    m.lastAct = "onTrailerFound"
    task = event.getRoSGNode()
    if m.trailerTask = invalid or not task.isSameNode(m.trailerTask) then return
    m.trailerTask = invalid
    r = task.result
    if r = invalid or Str_Of(r.url) = "" or not m.detailsOpen or task.tag <> m.ctx.metaId then return
    r.title = m.ctx.title
    m.ctx.trailer = r
    renderDetailButtons()
    if Bool_Of(St_Pref("trailerAutoplay"), false) and m.details.visible
        auto = {}
        auto.Append(r)
        auto.delay = ToInt(St_Pref("trailerDelay"), 7)
        m.details.trailer = auto
    end if
end sub

sub openTrailer(t as object)
    m.details.trailer = {}
    m.trailerOpen = true
    m.trailerPlayer.visible = true
    m.trailerPlayer.trailer = t
    m.trailerPlayer.setFocus(true)
end sub

sub onTrailerEvent()
    m.lastAct = "onTrailerEvent"
    ev = m.trailerPlayer.event
    if ev = invalid then return
    m.trailerOpen = false
    m.trailerPlayer.visible = false
    m.trailerPlayer.trailer = { url: "" }
    if Bool_Of(ev.error, false) then showMessage(L("Tráiler no disponible"), L("No se pudo reproducir el tráiler de este título en Roku."))
    focusCurrent()
end sub

sub onStallTimer()
    m.lastAct = "onStallTimer"
    if m.ctx = invalid or not m.player.visible or m.ctx.playingStream = invalid then return
    video = m.playerVideo
    if video.position >= 1 then return
    state = video.state
    if state = "error" or state = "finished" then return
    if state = "buffering"
        pct = -1
        info = video.bufferingStatus
        if type(info) = "roAssociativeArray" and info.percentage <> invalid then pct = ToInt(info.percentage, -1)
        checks = ToInt(m.ctx.stallChecks, 0)
        moved = pct <> ToInt(m.ctx.stallPct, -1)
        m.ctx.stallPct = pct
        m.ctx.stallChecks = checks + 1
        if moved or checks < 1
            m.stallTimer.control = "start"
            return
        end if
    end if
    if not nextAttempt(0) then Play_Fail(0, playbackFailureText(L("la fuente no empezó a reproducirse")))
end sub

sub Watched_Finish()
    if Bool_Of(m.ctx.watchedSaved, false) then return
    kind = LCase(Str_Of(m.ctx.kind))
    if kind = "tv" then kind = "series"
    if kind <> "movie" and kind <> "series" then return
    m.ctx.watchedSaved = true
    season = invalid
    episode = invalid
    if kind = "series"
        s = ToInt(m.ctx.epSeason, -1)
        e = ToInt(m.ctx.epEpisode, -1)
        if s < 0 or e <= 0 then return
        season = s
        episode = e
    end if
    key = St_WatchedKey(m.ctx.metaId, season, episode)
    if St_Watched().DoesExist(key) then return
    St_SetWatched([{ id: m.ctx.metaId, kind: kind, title: m.ctx.title, season: season, episode: episode }], true, false)
    if kind = "movie" then Watched_Refresh(m.ctx.metaId, true)
end sub

function Px_Headers(url as string, have as object) as object
    out = []
    cut = Instr(1, url, "/px/")
    if cut = 0 then return out
    token = Mid(url, cut + 4)
    slash = Instr(1, token, "/")
    if slash > 0 then token = Left(token, slash - 1)
    dot = Instr(1, token, ".")
    if dot > 0 then token = Left(token, dot - 1)
    token = token.Replace("-", "+").Replace("_", "/")
    while Len(token) mod 4 <> 0
        token = token + "="
    end while
    raw = CreateObject("roByteArray")
    raw.FromBase64String(token)
    data = ParseJson(raw.ToAsciiString())
    if type(data) <> "roAssociativeArray" or type(data.h) <> "roAssociativeArray" then return out
    taken = {}
    for each h in have
        if IsStr(h)
            c = Instr(1, h, ":")
            if c > 1 then taken[LCase(Left(h, c - 1).Trim())] = true
        end if
    end for
    for each k in data.h
        if not taken.DoesExist(LCase(k)) and IsStr(data.h[k]) and data.h[k] <> "" then out.Push(k + ": " + data.h[k])
    end for
    return out
end function

function Fmt_Host(url as string) as string
    u = LCase(url)
    cut = Instr(1, u, "://")
    if cut = 0 then return ""
    u = Mid(u, cut + 3)
    slash = Instr(1, u, "/")
    if slash > 0 then u = Left(u, slash - 1)
    return u
end function

sub Fmt_Remember(url as string)
    attempts = m.ctx.attempts
    index = ToInt(m.ctx.attempt, 0)
    host = Fmt_Host(url)
    if host = "" or type(attempts) <> "roArray" or index >= attempts.Count() then return
    fmt = Str_Of(attempts[index].fmt)
    hosts = St_Get("fmtHosts", {})
    if type(hosts) <> "roAssociativeArray" then hosts = {}
    if index = 0 and not hosts.DoesExist(host) then return
    if hosts.DoesExist(host) and Str_Of(hosts[host]) = fmt then return
    if hosts.Count() > 60 then hosts = {}
    hosts[host] = fmt
    St_Set("fmtHosts", hosts)
end sub

function Fmt_Prefer(attempts as dynamic, url as string) as dynamic
    if type(attempts) <> "roArray" or attempts.Count() < 2 then return attempts
    hosts = St_Get("fmtHosts", {})
    host = Fmt_Host(url)
    if type(hosts) <> "roAssociativeArray" or not hosts.DoesExist(host) then return attempts
    want = Str_Of(hosts[host])
    if Str_Of(attempts[0].fmt) = want then return attempts
    for i = 1 to attempts.Count() - 1
        if Str_Of(attempts[i].fmt) = want
            out = [attempts[i]]
            for j = 0 to attempts.Count() - 1
                if j <> i then out.Push(attempts[j])
            end for
            return out
        end if
    end for
    return attempts
end function

function Stream_Heads(s as object, url as string) as object
    heads = []
    if type(s.headers) = "roArray" then heads.Append(s.headers)
    heads.Append(Px_Headers(url, heads))
    return heads
end function

function Hlsp_Needed(url as string) as boolean
    if m.server = invalid then return false
    if Stream_Format(url) <> "hls" then return false
    low = LCase(url)
    if Left(low, 4) <> "http" then return false
    if Instr(1, low, "/live/") > 0 or Instr(1, low, "127.0.0.1:8888") > 0 then return false
    return true
end function

sub Switch_Attempt(position as integer)
    attempts = m.ctx.attempts
    if m.ctx.playingStream = invalid or type(attempts) <> "roArray" then return
    if attempts.Count() < 2
        Toast_Show(L("Este enlace solo tiene una forma de abrirse."))
        return
    end if
    nxt = ToInt(m.ctx.attempt, 0) + 1
    if nxt >= attempts.Count() then nxt = 0
    m.ctx.attempt = nxt
    m.ctx.savedLink = false
    m.ctx.stallChecks = 0
    if position > 10 then m.ctx.startAt = position
    refreshResume()
    text = L("Forma {n} de {t}").Replace("{n}", (nxt + 1).ToStr()).Replace("{t}", attempts.Count().ToStr()) + ": " + Switch_Name(attempts[nxt])
    Load_Note(L("Cambiando la forma de abrir el enlace...") + chr(10) + text)
    launchAttempt()
    Toast_Show(text)
end sub

function Switch_Name(attempt as object) as string
    url = LCase(Str_Of(attempt.url))
    if Instr(1, url, "127.0.0.1:8888/hlsp/") > 0 then return L("HLS limpiado en el Roku")
    if Instr(1, url, "127.0.0.1:8888/hls.m3u8") > 0 then return L("TS en lista HLS")
    fmt = Str_Of(attempt.fmt)
    if fmt = "" then return L("Automática")
    return UCase(fmt)
end function

sub Comment_Open(index as integer)
    ex = m.details.extra
    if ex = invalid or type(ex.comments) <> "roArray" or index < 0 or index >= ex.comments.Count() then return
    c = ex.comments[index]
    title = Str_Of(c.user)
    if ToInt(c.rating, 0) > 0 then title = title + "  ·  " + ToInt(c.rating, 0).ToStr() + "/10"
    text = Str_Of(c.text)
    if Len(text) > 1400 then text = Left(text, 1400).Trim() + "..."
    if Bool_Of(c.translated, false) and Len(text) < 900
        original = Str_Of(c.original)
        if Len(original) > 600 then original = Left(original, 600).Trim() + "..."
        text = text + chr(10) + chr(10) + L("Original:") + " " + original
    end if
    showMessage(title, text)
end sub

sub Load_Status(text as string)
    if m.player <> invalid then m.player.loadStatus = text
end sub

sub Load_Note(text as string)
    if m.player <> invalid then m.player.loadNote = text
end sub

function Source_Label(s as object) as string
    if type(s) <> "roAssociativeArray" then return ""
    parts = []
    for each v in [s.addon, s.name, s.label]
        t = Str_Of(v).Replace(chr(13), " ").Replace(chr(10), " ").Trim()
        if t <> "" and parts.Count() < 2
            dup = false
            for each p in parts
                if p = t then dup = true
            end for
            if not dup then parts.Push(t)
        end if
    end for
    text = parts.Join("  ·  ")
    if Len(text) > 90 then text = Left(text, 90).Trim() + "..."
    return text
end function

sub Loader_Begin()
    showPlayer(0)
    Load_Status(L("Buscando fuentes..."))
end sub

sub Play_Fail(position as integer, text as string, allowDebridSkip = false as boolean, allowUnsupported = false as boolean)
    if Failover_Next(position, allowDebridSkip, allowUnsupported) then return
    exhausted = (Bool_Of(St_Pref("sourceFailover"), false) or allowDebridSkip or allowUnsupported) and ToInt(m.ctx.failovers, 0) > 0
    closePlayer(false)
    if (exhausted or allowUnsupported) and type(m.ctx.streams) = "roArray" and m.ctx.streams.Count() > 1
        m.ctx.failovers = 0
        m.ctx.tried = {}
        openStreams()
        if allowUnsupported
            Toast_Show(text)
        else
            Toast_Show(L("Ninguna de las fuentes que se probaron funcionó. Elige otra."))
        end if
        return
    end if
    showMessage(L("No se pudo reproducir"), text)
end sub

function Failover_Next(position as integer, forceAuto = false as boolean, allowUnsupported = false as boolean) as boolean
    autoOn = forceAuto and ( (m.ctx.auto <> invalid and Bool_Of(m.ctx.auto.active, false)) or Bool_Of(m.ctx.nextAuto, false) )
    if not Bool_Of(St_Pref("sourceFailover"), false) and not autoOn and not allowUnsupported then return false
    streams = m.ctx.streams
    if type(streams) <> "roArray" or streams.Count() < 2 then return false
    limit = ToInt(St_Pref("failoverCount"), 2)
    if limit < 1 then limit = 1
    done = ToInt(m.ctx.failovers, 0)
    if done >= limit then return false
    tried = m.ctx.tried
    if type(tried) <> "roAssociativeArray" then tried = {}
    tried[Str_Of(m.ctx.playingUrl)] = true
    m.ctx.tried = tried
    index = Failover_Pick(streams, tried)
    if index < 0 then return false
    m.ctx.failovers = done + 1
    if allowUnsupported
        status = L("Formato no compatible. Probando otra fuente ({n} de {t})...").Replace("{n}", m.ctx.failovers.ToStr()).Replace("{t}", limit.ToStr())
    else
        status = L("La fuente falló. Probando otra ({n} de {t})...").Replace("{n}", m.ctx.failovers.ToStr()).Replace("{t}", limit.ToStr())
    end if
    start = 0
    if position > 10 then start = position
    m.ctx.reusedPlay = false
    label = Source_Label(streams[index])
    if label <> "" then status = status + chr(10) + label
    Load_Note(status)
    playStream(index, start)
    if label <> "" then Toast_Show(label)
    return true
end function

function Failover_Pick(streams as object, tried as object, opts = invalid as dynamic) as integer
    if type(streams) <> "roArray" or streams.Count() = 0 then return -1
    if type(tried) <> "roAssociativeArray" then tried = {}
    pool = []
    map = []
    for i = 0 to streams.Count() - 1
        s = streams[i]
        if type(s) = "roAssociativeArray" and not tried.DoesExist(Str_Of(s.url)) and not Stream_Unplayable(s) and not Audio_Unplayable(s)
            pool.Push(s)
            map.Push(i)
        end if
    end for
    if pool.Count() = 0 then return -1
    if type(opts) <> "roAssociativeArray"
        if m.ctx <> invalid and type(m.ctx.auto) = "roAssociativeArray" then opts = m.ctx.auto else opts = {}
    end if
    pick = -1
    if Str_Of(opts.mode) = "regex" then pick = Autoplay_Pick(pool, { mode: "regex", regex: opts.regex, addons: opts.addons, scope: "", file: "", binge: "" })
    if pick < 0 then pick = Autoplay_Pick(pool, { mode: "first", addons: opts.addons, scope: "", file: "", binge: "" })
    if pick < 0 then pick = Autoplay_Pick(pool, { mode: "first", scope: "", file: "", binge: "" })
    if pick < 0 then return -1
    return map[pick]
end function

function Play_Pos() as float
    here = m.playerVideo.position
    if m.player <> invalid and m.player.pipe then here = here + m.player.pipeBase
    return here
end function

function Play_Dur() as float
    if m.player <> invalid and m.player.pipe and m.player.pipeDur > 0 then return m.player.pipeDur
    return m.playerVideo.duration
end function

function Pipe_Start(src as string, size as dynamic) as boolean
    s = m.ctx.playingStream
    if s = invalid then return false
    kind = LCase(Str_Of(m.ctx.kind))
    if kind = "tv" or kind = "channel" or kind = "channels" or kind = "events" or kind = "live" then return false
    task = CreateObject("roSGNode", "TsPipeTask")
    if task = invalid then return false
    task.url = src
    task.headers = Stream_Heads(s, src)
    task.observeField("ready", "onPipeReady")
    task.observeField("failed", "onPipeFailed")
    task.observeField("landed", "onPipeLanded")
    m.pipeTask = task
    m.ctx.pipeWait = { src: src, size: size }
    Load_Status(L("Abriendo el video..."))
    task.control = "RUN"
    return true
end function

sub Pipe_Stop()
    if m.pipeTask <> invalid
        m.pipeTask.unobserveField("ready")
        m.pipeTask.unobserveField("failed")
        m.pipeTask.unobserveField("landed")
        m.pipeTask.stop = true
        m.pipeTask = invalid
    end if
    if m.ctx <> invalid then m.ctx.pipe = invalid
    if m.player <> invalid
        m.player.pipe = false
        m.player.pipeBase = 0.0
        m.player.pipeDur = 0.0
        m.player.pipeTracks = []
    end if
end sub

sub onPipeReady(event as object)
    m.lastAct = "onPipeReady"
    task = event.getRoSGNode()
    if m.pipeTask = invalid or not task.isSameNode(m.pipeTask) or m.ctx.playingStream = invalid or not m.player.visible then return
    tracks = task.tracks
    if type(tracks) <> "roArray" then tracks = []
    pick = Pipe_PickAudio(tracks)
    task.audio = pick
    m.ctx.pipe = { port: task.port, audio: pick, gen: 0 }
    m.player.pipeDur = task.duration
    m.player.pipeTracks = tracks
    m.player.pipeAudio = pick
    wrapped = [{ url: "http://127.0.0.1:" + task.port.ToStr() + "/v.ts", fmt: "ts", pipe: true }]
    wrapped.Append(m.ctx.attempts)
    m.ctx.attempts = wrapped
    m.ctx.attempt = 0
    Dbg_Log("pipe play port=" + task.port.ToStr() + " audio=" + pick.ToStr() + " tracks=" + tracks.Count().ToStr())
    Play_Begin()
end sub

sub onPipeFailed(event as object)
    m.lastAct = "onPipeFailed"
    task = event.getRoSGNode()
    if m.pipeTask = invalid or not task.isSameNode(m.pipeTask) then return
    Pipe_Stop()
    if m.ctx.playingStream = invalid or not m.player.visible then return
    pending = m.ctx.pipeWait
    if type(pending) = "roAssociativeArray" and m.server <> invalid
        m.server.hls = { url: pending.src, size: pending.size, duration: Probe_Duration() }
        m.hlsSerial = ToInt(m.hlsSerial, 0) + 1
        wrapped = [{ url: "http://127.0.0.1:8888/hls.m3u8?v=" + m.hlsSerial.ToStr(), fmt: "hls" }]
        wrapped.Append(m.ctx.attempts)
        m.ctx.attempts = wrapped
    end if
    Play_Begin()
end sub

sub onPipeLanded(event as object)
    task = event.getRoSGNode()
    if m.pipeTask = invalid or not task.isSameNode(m.pipeTask) then return
    at = event.getData()
    if at >= 0 and m.player.pipe then m.player.pipeBase = at
end sub

function Pipe_PickAudio(tracks as object) as integer
    if tracks.Count() <= 1 then return 0
    for each code in [Str_Of(St_Pref("audioLang")), Str_Of(St_Pref("audioLang2"))]
        wanted = Lang_Resolve(code, "")
        if wanted <> ""
            for i = 0 to tracks.Count() - 1
                if Lang_Matches(Str_Of(tracks[i].lang), wanted) then return i
            end for
        end if
    end for
    return 0
end function
