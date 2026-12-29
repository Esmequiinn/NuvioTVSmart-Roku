' A channel's link comes in two forms: a playlist (.m3u8) and the raw stream (.ts).
' Most providers have both. Some send the raw stream for both names, which a Roku
' only plays when it is told so.
function Form_Links(url as string) as object
    u = url.Trim()
    q = Instr(1, u, "?")
    path = u
    query = ""
    if q > 0
        path = Left(u, q - 1)
        query = Mid(u, q)
    end if
    if LCase(Right(path, 3)) = ".ts" then return { hls: Left(path, Len(path) - 3) + ".m3u8" + query, raw: u }
    if CreateObject("roRegex", "^https?://.+/[^/]+/[^/]+/\d+\.m3u8$", "i").IsMatch(path) then return { hls: u, raw: Left(path, Len(path) - 5) + ".ts" + query }
    return { hls: u, raw: "" }
end function

function Form_List(key as string) as string
    return key.Split(":")[0]
end function

' True if this playlist's channels start with the raw stream.
function Form_Known(key as string) as boolean
    if type(m.rawLists) <> "roAssociativeArray" then m.rawLists = St_Get("iptvRaw", invalid)
    if type(m.rawLists) <> "roAssociativeArray" then m.rawLists = {}
    return m.rawLists.DoesExist(Form_List(key))
end function

sub Form_Learn(key as string, raw as boolean)
    if key = "" or Form_Known(key) = raw then return
    if raw then m.rawLists[Form_List(key)] = true else m.rawLists.Delete(Form_List(key))
    St_Set("iptvRaw", m.rawLists)
end sub

' The link to start a channel with, and the other form if that one fails ("" if none).
function Form_First(key as string, url as string) as string
    links = Form_Links(url)
    m.formRaw = links.raw <> "" and Form_Known(key)
    if m.formRaw then return links.raw
    return links.hls
end function

function Form_Other(url as string) as string
    links = Form_Links(url)
    if links.raw = "" then return ""
    m.formRaw = not m.formRaw
    if m.formRaw then return links.raw
    return links.hls
end function

function Form_IsRaw(url as string) as boolean
    return LCase(Right(url.Split("?")[0], 3)) = ".ts"
end function

' The stream opened, but this Roku has no decoder for it. Trying again won't help.
function Form_NoDecoder(errorText as dynamic) as boolean
    return Instr(1, LCase(Str_Of(errorText)), "unsupported") > 0
end function
