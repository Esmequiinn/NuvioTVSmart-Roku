sub init()
    m.top.functionName = "execute"
end sub

sub execute()
    request = m.top.request
    if request.mode = "cloud"
        Cloud_SaveSpot(request.videoId, request.position, request.duration)
    else
        St_SaveProgress(request.entry)
    end if
    m.top.result = true
end sub
