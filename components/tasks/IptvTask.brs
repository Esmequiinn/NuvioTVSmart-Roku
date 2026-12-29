sub init()
    m.top.functionName = "execute"
end sub

sub execute()
    mode = m.top.mode
    p = m.top.params
    if p = invalid then p = {}
    if mode = "load"
        m.iptvGen = ToInt(p.gen, 0)
        force = Bool_Of(p.force, false)
        r = Iptv_Load(force)
        pack = r.pack
        if pack = invalid then pack = { ok: Bool_Of(r.ok, false), errors: r.errors, count: 0 }
        pack.errors = r.errors
        count = ToInt(pack.count, 0)
        m.top.channels = pack
        rows = { text: Str_Of(pack.rows) }
        r.Delete("pack")
        pack = invalid
        if count > 0 and App_Lite()
            Dbg_Log("iptv sent " + count.ToStr() + Dbg_Mem())
            clock = CreateObject("roTimespan")
            while not m.top.ack and clock.TotalMilliseconds() < 30000
                sleep(150)
            end while
            Dbg_Log("iptv ack " + clock.TotalMilliseconds().ToStr() + "ms")
            if count > Iptv_BigList() then sleep(3000)
        end if
        if Bool_Of(r.vodChanged, false) then m.top.vod = { changed: true }
        wanted = r.wanted
        if type(wanted) <> "roAssociativeArray" then wanted = {}
        epgs = r.epgs
        if type(epgs) <> "roArray" then epgs = []
        if Iptv_Stale()
            Dbg_Log("iptv load replaced, stop")
            return
        end if
        if epgs.Count() = 0
            if App_Lite() then Iptv_EpgDrop()
            m.top.result = { mode: "epg", ok: true, count: 0, none: true }
        else
            res = Iptv_Epg(force or Bool_Of(p.forceEpg, false), epgs, wanted, rows)
            res.mode = "epg"
            m.top.result = res
        end if
        rows = invalid
        wanted = invalid
        r = invalid
        if Vod_Building() and not Iptv_Stale()
            if App_Lite() then Dbg_Log("vod start" + Dbg_Mem())
            if Vod_Finish() then m.top.vod = { changed: true }
        end if
    else if mode = "guide"
        ids = p.ids
        if type(ids) <> "roArray" then ids = []
        shift = ToInt(p.shift, 0)
        guide = Iptv_Guide(ids, shift)
        none = []
        keys = p.keys
        if App_Lite() and type(keys) = "roAssociativeArray" and keys.Count() > 0
            reqs = []
            for each id in ids
                if id <> "" and not guide.DoesExist(LCase(id)) and keys.DoesExist(id) then reqs.Push({ id: LCase(id), key: keys[id] })
            end for
            if reqs.Count() > 0
                got = Iptv_ShortEpg(reqs, shift)
                for each k in got.guide
                    guide[k] = got.guide[k]
                end for
                none = got.none
            end if
        end if
        m.top.result = { mode: "guide", ok: true, guide: guide, none: none, token: Str_Of(p.token) }
    else if mode = "vodCandidates"
        m.top.result = { mode: "vodCandidates", list: Vod_Candidates(Str_Of(p.query), Str_Of(p.kind)) }
    else if mode = "vodFix"
        Vod_Fix(Str_Of(p.ref), Str_Of(p.id))
        m.top.result = { mode: "vodFix", id: Str_Of(p.id) }
    else if mode = "art"
        titles = p.titles
        if type(titles) <> "roArray" then titles = []
        m.top.result = { mode: "art", art: Iptv_Art(titles) }
    end if
end sub
