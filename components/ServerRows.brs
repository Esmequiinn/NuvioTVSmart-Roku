function Srv_HomeRows(limit as integer) as object
    rows = []
    for each sv in Srv_List()
        if sv.on <> false and type(sv.libs) = "roArray"
            for each lib in sv.libs
                if lib.on <> false
                    if Str_Of(sv.kind) = "plex" then row = Plex_LibraryRow(sv, lib, limit) else row = Srv_LibraryRow(sv, lib, limit)
                    if row <> invalid then rows.Push(row)
                end if
            end for
        end if
    end for
    return rows
end function

function Srv_LibraryRow(sv as object, lib as object, limit as integer) as dynamic
    if limit < 10 then limit = 20
    res = Srv_LibraryMetas(sv, lib, limit, true)
    return Srv_RowFrom(sv, lib, res)
end function

function Srv_RowFrom(sv as object, lib as object, res as object) as dynamic
    out = []
    for each meta in res.metas
        out.Push(Catalog_ItemData(meta, lib.kind, ""))
    end for
    if out.Count() = 0 then return invalid
    if res.total > res.fetched then out.Push({ title: L("Ver todo"), kind: "seeall", metaId: "", poster: "", gridKey: Srv_GridKey(sv, lib) })
    return { key: "srv:" + sv.id + ":" + lib.id, name: lib.name + "  ·  " + sv.name, kind: lib.kind, shape: "poster", items: out }
end function

function Srv_LibraryMetas(sv as object, lib as object, limit as integer, recent as boolean) as object
    res = { metas: [], total: 0, fetched: 0 }
    if Str_Of(sv.kind) = "plex" then return Plex_LibraryMetas(sv, lib, limit, recent)
    itemType = "Movie"
    if lib.kind = "series" then itemType = "Series"
    sortBy = "SortName"
    order = "Ascending"
    if recent
        sortBy = "DateCreated,SortName"
        order = "Descending"
    end if
    q = Srv_UserQuery(sv)
    q.Append([["parentId", lib.id], ["recursive", "true"], ["includeItemTypes", itemType], ["fields", "ProviderIds,Overview,Genres,ProductionYear"], ["sortBy", sortBy], ["sortOrder", order], ["limit", limit.ToStr()], ["enableTotalRecordCount", "true"], ["imageTypeLimit", "1"], ["enableImageTypes", "Primary,Backdrop"]])
    r = Srv_Get(sv, Srv_ItemsPath(sv), q, 30000)
    items = Srv_J(r.json, "Items")
    if type(items) <> "roArray" then return res
    res.fetched = items.Count()
    res.total = ToInt(Srv_J(r.json, "TotalRecordCount"), items.Count())
    for each it in items
        ids = Srv_Ids(it)
        mid = ""
        if Left(ids.imdb, 2) = "tt" then mid = ids.imdb
        if mid = "" and ids.tmdb <> "" then mid = "tmdb:" + ids.tmdb
        if mid <> ""
            iid = Str_Of(Srv_J(it, "Id"))
            genres = Srv_J(it, "Genres")
            if type(genres) <> "roArray" then genres = []
            res.metas.Push({ id: mid, type: lib.kind, name: Str_Of(Srv_J(it, "Name")), poster: Srv_Image(sv, iid, "Primary", 342), background: Srv_Image(sv, iid, "Backdrop", 1280), releaseInfo: Str_Any(Srv_J(it, "ProductionYear")), genres: genres, description: Str_OneLine(Str_Of(Srv_J(it, "Overview"))) })
        end if
    end for
    return res
end function

function Plex_LibraryRow(sv as object, lib as object, limit as integer) as dynamic
    if limit < 10 then limit = 20
    return Srv_RowFrom(sv, lib, Plex_LibraryMetas(sv, lib, limit, true))
end function

