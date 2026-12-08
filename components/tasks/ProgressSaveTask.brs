sub init()
    m.top.functionName = "execute"
end sub

sub execute()
    try
        ProgressSave_Run(m.top.request)
        m.top.result = { ok: true }
    catch e
        m.top.result = { ok: false, error: Str_Of(e.message) }
    end try
end sub

sub ProgressSave_Run(request as object)
    m.stProgressTask = true
    m.stProgressProfile = request.profileId
    if request.mode = "cloud"
        Cloud_SaveSpot(request.videoId, request.position, request.duration)
    else
        St_SaveProgress(request.entry)
    end if
end sub
