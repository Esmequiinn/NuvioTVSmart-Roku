sub init()
    m.top.functionName = "Index_Run"
end sub

sub Index_Run()
    problem = ""
    try
        St_Migrate()
    catch e
        problem = "migrate: " + Str_Of(e.message)
    end try
    fs = St_Fs()
    files = {}
    for each root in ["cachefs:/", "tmp:/"]
        try
            if fs.Exists(root)
                for each item in fs.GetDirectoryListing(root)
                    if LCase(Right(item, 5)) = ".json"
                        key = Left(item, Len(item) - 5)
                        if not files.DoesExist(key) then files[key] = root + item
                    end if
                end for
            end if
        catch e
            if problem <> "" then problem = problem + "; "
            problem = problem + root + " " + Str_Of(e.message)
        end try
    end for
    m.top.result = { files: files, error: problem }
end sub
