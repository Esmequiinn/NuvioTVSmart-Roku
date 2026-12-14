sub init()
    m.top.functionName = "execute"
end sub

sub execute()
    fs = St_Fs()
    files = {}
    errText = ""
    for each root in ["cachefs:/", "tmp:/"]
        try
            if fs.Exists(root)
                for each fileName in fs.GetDirectoryListing(root)
                    if Right(LCase(fileName), 5) = ".json"
                        key = Left(fileName, Len(fileName) - 5)
                        path = root + fileName
                        keep = false
                        for each prefix in ["reg_", "subdelay_", "progdel_", "watched_", "trackops_", "watchops_", "links_", "badges_", "tdrop_", "tops_", "tlib_", "tprogress_", "rates_", "names_", "collections_", "badgefrom_"]
                            if Left(key, Len(prefix)) = prefix then keep = true
                        end for
                        if keep and not files.DoesExist(key) then files[key] = path
                    end if
                end for
            end if
        catch e
            if errText <> "" then errText = errText + "; "
            errText = errText + root + ": " + Str_Of(e.message)
        end try
    end for
    m.top.result = { files: files, error: errText }
end sub
