sub Cloud_SaveSpot(videoId as string, position as integer, total as integer)
    spots = St_Get("cloudSpots", {})
    if type(spots) <> "roAssociativeArray" then spots = {}
    if position < 10 or (total > 0 and position > total * 0.95)
        if not spots.DoesExist(videoId) then return
        spots.Delete(videoId)
    else
        spots[videoId] = { p: position, d: total, t: CreateObject("roDateTime").AsSeconds() }
    end if
    if spots.Count() > 200
        oldest = ""
        best = 0
        for each k in spots
            if oldest = "" or ToInt(spots[k].t, 0) < best
                oldest = k
                best = ToInt(spots[k].t, 0)
            end if
        end for
        spots.Delete(oldest)
    end if
    St_Set("cloudSpots", spots)
end sub
