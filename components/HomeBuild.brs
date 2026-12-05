function Home_Build(rows as object, prefs as object, withCollections as boolean) as object
    root = CreateObject("roSGNode", "ContentNode")
    for each cw in Content_ContinueRows()
        root.appendChild(cw)
    end for
    hidden = prefs.hidden
    if type(hidden) <> "roAssociativeArray" then hidden = {}
    today = ""
    if Bool_Of(St_Pref("hideUnreleased"), false) then today = Left(CreateObject("roDateTime").ToISOString(), 10)
    for each r in rows
        if type(r) = "roAssociativeArray" and type(r.items) = "roArray" and r.items.Count() > 0 and not hidden.DoesExist(Str_Of(r.key))
            row = root.createChild("ContentNode")
            row.title = Str_Glyphs(Str_Of(r.name)).Trim() + "  ·  " + TypePlural(Str_Of(r.kind))
            if type(prefs.titles) = "roAssociativeArray" and IsStr(prefs.titles[r.key]) then row.title = Str_Glyphs(prefs.titles[r.key]).Trim()
            row.addFields({ key: Str_Of(r.key), shape: Str_Of(r.shape) })
            for each item in r.items
                if today = "" or not Item_Unreleased(item, today) then Content_Item(row, item)
            end for
            if row.getChildCount() = 0 then root.removeChild(row)
        end if
    end for
    if withCollections
        Collections_Rows(root, prefs)
    else
        Rows_Sort(root, prefs.order)
    end if
    return root
end function

sub Collections_Rows(root as object, prefs as object)
    cols = St_ReadFile("collections_" + St_ActiveProfile().id)
    if type(cols) <> "roArray" or cols.Count() = 0 then return
    hidden = prefs.hidden
    if type(hidden) <> "roAssociativeArray" then hidden = {}
    for each col in cols
        if type(col) = "roAssociativeArray" and type(col.folders) = "roArray" and col.folders.Count() > 0
            key = "col:" + Str_Of(col.id)
            if not hidden.DoesExist(key)
                row = root.createChild("ContentNode")
                row.title = Str_Glyphs(Str_Of(col.title)).Trim()
                shape = "square"
                first = col.folders[0]
                if type(first) = "roAssociativeArray" and Str_Of(first.shape) <> "" then shape = first.shape
                row.addFields({ key: key, shape: shape, pinned: Bool_Of(col.pin, false) })
                for each folder in col.folders
                    if type(folder) = "roAssociativeArray"
                        cover = Img_Fix(Str_Of(folder.cover))
                        if cover = "" then cover = Img_Fix(Str_Of(col.backdrop))
                        item = Content_Item(row, {
                            title: Str_Glyphs(Str_Of(folder.title)).Trim()
                            poster: cover
                            logo: Img_Fix(Str_Of(folder.logo))
                            description: ""
                            kind: "folder"
                            metaId: "folder:" + Str_Of(col.id) + ":" + Str_Of(folder.id)
                            videoId: ""
                            background: Img_Fix(Folder_Back(folder))
                            metaLine: Str_Of(col.title)
                            episodeLabel: ""
                            progress: 0.0
                        })
                        item.addFields({ gif: Img_Fix(Str_Of(folder.gif)), heroVideo: Str_Of(folder.video), colTitle: Str_Glyphs(Str_Of(col.title)).Trim(), hideTitle: Bool_Of(folder.hideTitle, false), folder: { title: Str_Of(folder.title), sources: folder.sources, backdrop: Str_Of(folder.backdrop) } })
                    end if
                end for
            end if
        end if
    end for
    Rows_Sort(root, prefs.order)
end sub

sub Rows_Sort(root as object, order as dynamic)
    rank = {}
    if type(order) = "roArray"
        for i = 0 to order.Count() - 1
            if IsStr(order[i]) then rank[order[i]] = i
        end for
    end if
    entries = []
    for i = 0 to root.getChildCount() - 1
        row = root.getChild(i)
        r = 100000 + i
        if row.id = "cw"
            r = -2
        else if row.hasField("pinned") and row.pinned
            r = -1
        else if row.hasField("key") and rank.DoesExist(row.key)
            r = rank[row.key]
        end if
        entries.Push({ row: row, r: r })
    end for
    sorted = []
    while entries.Count() > 0
        best = 0
        for j = 1 to entries.Count() - 1
            if entries[j].r < entries[best].r then best = j
        end for
        sorted.Push(entries[best].row)
        entries.Delete(best)
    end while
    root.removeChildrenIndex(root.getChildCount(), 0)
    root.appendChildren(sorted)
end sub

function Folder_Back(folder as object) as string
    if Str_Of(folder.backdrop) <> "" then return folder.backdrop
    return Str_Of(folder.cover)
end function
