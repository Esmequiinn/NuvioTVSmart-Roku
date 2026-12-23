sub init()
    m.top.functionName = "Pipe_Run"
end sub

sub Pipe_Run()
    m.port = CreateObject("roMessagePort")
    m.top.observeField("stop", m.port)
    m.halt = false
    m.heads = m.top.headers
    if type(m.heads) <> "roAssociativeArray" then m.heads = {}
    found = Pipe_Resolve(Pipe_Plain(m.top.url))
    if found = invalid
        Pipe_Fail("resolve")
        return
    end if
    m.src = found.url
    m.size = found.size
    if m.size < 1000000&
        Pipe_Fail("size")
        return
    end if
    head = Pipe_Get(0&, 188 * 2000)
    if head = invalid
        Pipe_Fail("head")
        return
    end if
    m.start = Pipe_Sync(head)
    if m.start < 0
        Pipe_Fail("sync")
        return
    end if
    prog = Pipe_Program(head, m.start)
    if prog = invalid
        Pipe_Fail("pmt")
        return
    end if
    m.pmtPid = prog.pmt
    m.videoPid = prog.video
    m.videoKind = prog.videoKind
    m.audios = prog.audios
    m.first = Pipe_FirstPts(head, m.start, m.videoPid)
    duration = 0.0
    tailLen = 188 * 3000
    tailAt = m.size - tailLen
    tailAt = tailAt - ((tailAt - m.start) mod 188&)
    if tailAt > m.start and m.first >= 0
        tail = Pipe_Get(tailAt, tailLen)
        if tail <> invalid
            last = Pipe_LastPts(tail, m.videoPid)
            if last >= 0
                diff = last - m.first
                if diff < 0 then diff = diff + 8589934592.0
                duration = diff / 90000.0
            end if
        end if
    end if
    tracks = []
    for each a in m.audios
        tracks.Push({ lang: a.lang, pid: a.pid })
    end for
    m.crcTable = Pipe_CrcTable()
    m.listener = invalid
    for p = 8890 to 8899
        sock = CreateObject("roStreamSocket")
        sock.SetMessagePort(m.port)
        addr = CreateObject("roSocketAddress")
        addr.SetPort(p)
        sock.SetAddress(addr)
        sock.NotifyReadable(true)
        sock.Listen(4)
        if sock.eOK()
            m.listener = sock
            m.top.port = p
            exit for
        end if
        sock.Close()
    end for
    if m.listener = invalid
        Pipe_Fail("listen")
        return
    end if
    Dbg_Log("pipe ready size=" + m.size.ToStr() + " start=" + m.start.ToStr() + " dur=" + Int(duration).ToStr() + " audios=" + m.audios.Count().ToStr() + " pmt=" + m.pmtPid.ToStr() + " video=" + m.videoPid.ToStr())
    m.duration = duration
    m.packets = Int(Val(((m.size - m.start) \ 188&).ToStr()))
    m.top.size = m.size.ToStr()
    m.top.duration = duration
    m.top.tracks = tracks
    m.top.ready = true
    while not m.halt
        Pipe_Wait(250)
        if m.halt then exit while
        client = invalid
        if m.listener.IsReadable() then client = m.listener.Accept()
        while client <> invalid and not m.halt
            client.SetMessagePort(m.port)
            client.NotifyReadable(true)
            client.NotifyException(true)
            nextClient = Pipe_Serve(client)
            client.Close()
            client = nextClient
        end while
    end while
    m.listener.Close()
end sub

sub Pipe_Fail(reason as string)
    Dbg_Log("pipe failed " + reason)
    m.top.failed = reason
end sub

sub Pipe_Wait(ms as integer)
    ev = wait(ms, m.port)
    if type(ev) = "roSGNodeEvent" and ev.getField() = "stop" and ev.getData() = true then m.halt = true
end sub

function Pipe_Plain(url as string) as string
    u = url.Trim()
    if LCase(Left(u, 8)) = "https://" then u = "http://" + Mid(u, 9)
    return u
end function

function Pipe_Parse(url as string) as dynamic
    if LCase(Left(url, 7)) <> "http://" then return invalid
    rest = Mid(url, 8)
    cut = Instr(1, rest, "/")
    hostPart = rest
    path = "/"
    if cut > 0
        hostPart = Left(rest, cut - 1)
        path = Mid(rest, cut)
    end if
    host = hostPart
    portNum = 80
    colon = Instr(1, hostPart, ":")
    if colon > 0
        host = Left(hostPart, colon - 1)
        portNum = Int(Val(Mid(hostPart, colon + 1)))
        if portNum <= 0 then portNum = 80
    end if
    if host = "" then return invalid
    return { host: host, port: portNum, hostHeader: hostPart, path: path }
end function

function Pipe_Long(text as string) as longinteger
    n = 0&
    for i = 1 to Len(text)
        c = Asc(Mid(text, i, 1))
        if c >= 48 and c <= 57 then n = n * 10& + (c - 48)
    end for
    return n
end function

function Pipe_Connect(target as object) as dynamic
    addr = CreateObject("roSocketAddress")
    addr.SetHostName(target.host)
    addr.SetPort(target.port)
    if not addr.IsAddressValid() then return invalid
    sock = CreateObject("roStreamSocket")
    sock.SetSendToAddress(addr)
    if not sock.Connect()
        sock.Close()
        return invalid
    end if
    sock.SetMessagePort(m.port)
    sock.NotifyReadable(true)
    sock.NotifyWritable(false)
    sock.NotifyException(true)
    return sock
end function

function Pipe_SendText(sock as object, text as string) as boolean
    bytes = CreateObject("roByteArray")
    bytes.FromAsciiString(text)
    total = bytes.Count()
    sent = 0
    clock = CreateObject("roTimespan")
    while sent < total and clock.TotalMilliseconds() < 5000
        if m.halt or sock.IsException() then return false
        n = sock.Send(bytes, sent, total - sent)
        if n > 0
            sent = sent + n
        else if sock.eWouldBlock() or n = 0
            sock.NotifyWritable(true)
            Pipe_Wait(20)
            sock.NotifyWritable(false)
        else
            return false
        end if
    end while
    return sent >= total
end function

function Pipe_Open(url as string, method as string, startAt as longinteger) as dynamic
    target = Pipe_Parse(url)
    if target = invalid then return invalid
    sock = Pipe_Connect(target)
    if sock = invalid then return invalid
    crlf = Chr(13) + Chr(10)
    req = method + " " + target.path + " HTTP/1.1" + crlf + "Host: " + target.hostHeader + crlf
    hasAgent = false
    for each k in m.heads
        low = LCase(k)
        if low <> "host" and low <> "range" and low <> "connection" and low <> "accept-encoding"
            req = req + k + ": " + Str_Of(m.heads[k]) + crlf
            if low = "user-agent" then hasAgent = true
        end if
    end for
    if not hasAgent then req = req + "User-Agent: Mozilla/5.0" + crlf
    if startAt >= 0 then req = req + "Range: bytes=" + startAt.ToStr() + "-" + crlf
    req = req + "Accept: */*" + crlf + "Connection: close" + crlf + crlf
    if not Pipe_SendText(sock, req)
        sock.Close()
        return invalid
    end if
    buf = CreateObject("roByteArray")
    buf[16383] = 0
    total = 0
    endAt = -1
    clock = CreateObject("roTimespan")
    while clock.TotalMilliseconds() < 12000 and total < 16384
        if m.halt
            sock.Close()
            return invalid
        end if
        if sock.IsReadable()
            n = sock.Receive(buf, total, 16384 - total)
            if n > 0
                scanAt = total - 3
                if scanAt < 0 then scanAt = 0
                total = total + n
                for i = scanAt to total - 4
                    if buf[i] = 13 and buf[i + 1] = 10 and buf[i + 2] = 13 and buf[i + 3] = 10
                        endAt = i
                        exit for
                    end if
                end for
                if endAt >= 0 then exit while
            else if n = 0 or not sock.eWouldBlock()
                exit while
            end if
        else
            if sock.IsException() then exit while
            Pipe_Wait(20)
        end if
    end while
    if endAt < 0
        sock.Close()
        return invalid
    end if
    text = ""
    for i = 0 to endAt - 1
        text = text + Chr(buf[i])
    end for
    out = { sock: sock, code: 0, headers: {}, body: CreateObject("roByteArray"), bodyLen: total - endAt - 4 }
    lines = text.Split(Chr(10))
    first = lines[0].Trim().Split(" ")
    if first.Count() >= 2 then out.code = Int(Val(first[1]))
    for i = 1 to lines.Count() - 1
        ln = lines[i].Trim()
        colon = Instr(1, ln, ":")
        if colon > 0 then out.headers[LCase(Left(ln, colon - 1).Trim())] = Mid(ln, colon + 1).Trim()
    end for
    if out.bodyLen > 0
        out.body[out.bodyLen - 1] = 0
        for i = 0 to out.bodyLen - 1
            out.body[i] = buf[endAt + 4 + i]
        end for
    end if
    return out
end function

function Pipe_Absolute(base as string, loc as string) as string
    if LCase(Left(loc, 7)) = "http://" or LCase(Left(loc, 8)) = "https://" then return Pipe_Plain(loc)
    target = Pipe_Parse(base)
    if target = invalid then return loc
    if Left(loc, 1) = "/" then return "http://" + target.hostHeader + loc
    path = target.path
    q = Instr(1, path, "?")
    if q > 0 then path = Left(path, q - 1)
    slash = 0
    for i = Len(path) to 1 step -1
        if Mid(path, i, 1) = "/"
            slash = i
            exit for
        end if
    end for
    return "http://" + target.hostHeader + Left(path, slash) + loc
end function

function Pipe_Resolve(url as string) as dynamic
    current = url
    for hop = 0 to 6
        r = Pipe_Open(current, "GET", 0&)
        if r = invalid
            Dbg_Log("pipe open failed " + Left(current, 80))
            return invalid
        end if
        r.sock.Close()
        if r.code >= 300 and r.code < 400 and Str_Of(r.headers.location) <> ""
            current = Pipe_Absolute(current, Str_Of(r.headers.location))
        else if r.code = 206
            range = Str_Of(r.headers["content-range"])
            slash = Instr(1, range, "/")
            if slash = 0 then return invalid
            return { url: current, size: Pipe_Long(Mid(range, slash + 1)) }
        else
            Dbg_Log("pipe code=" + r.code.ToStr() + " " + Left(current, 80))
            return invalid
        end if
    end for
    return invalid
end function

function Pipe_Get(offset as longinteger, length as integer) as dynamic
    r = Pipe_Open(m.src, "GET", offset)
    if r = invalid then return invalid
    if r.code <> 206
        r.sock.Close()
        return invalid
    end if
    out = CreateObject("roByteArray")
    out[length - 1] = 0
    got = 0
    for i = 0 to r.bodyLen - 1
        if got >= length then exit for
        out[got] = r.body[i]
        got = got + 1
    end for
    clock = CreateObject("roTimespan")
    while got < length and clock.TotalMilliseconds() < 15000 and not m.halt
        if r.sock.IsReadable()
            n = r.sock.Receive(out, got, length - got)
            if n > 0
                got = got + n
            else if n = 0 or not r.sock.eWouldBlock()
                exit while
            end if
        else
            if r.sock.IsException() then exit while
            Pipe_Wait(20)
        end if
    end while
    r.sock.Close()
    if got < 188 * 10 then return invalid
    if got < length
        trimmed = CreateObject("roByteArray")
        trimmed[got - 1] = 0
        for i = 0 to got - 1
            trimmed[i] = out[i]
        end for
        return trimmed
    end if
    return out
end function

function Pipe_Sync(b as object) as integer
    n = b.Count()
    for i = 0 to 187
        if i + 376 < n and b[i] = 71 and b[i + 188] = 71 and b[i + 376] = 71 then return i
    end for
    return -1
end function

function Pipe_Pid(b as object, o as integer) as integer
    return (b[o + 1] and 31) * 256 + b[o + 2]
end function

function Pipe_Payload(b as object, o as integer) as integer
    afc = (b[o + 3] \ 16) and 3
    if afc = 0 or afc = 2 then return -1
    at = o + 4
    if afc = 3 then at = o + 5 + b[o + 4]
    if at >= o + 188 then return -1
    return at
end function

function Pipe_Section(b as object, o as integer) as integer
    if (b[o + 1] and 64) = 0 then return -1
    at = Pipe_Payload(b, o)
    if at < 0 then return -1
    s = at + 1 + b[at]
    if s + 12 > o + 188 then return -1
    return s
end function

function Pipe_IsAudio(kind as integer, b as object, at as integer, length as integer) as boolean
    if kind = 3 or kind = 4 or kind = 15 or kind = 17 or kind = 129 or kind = 135 then return true
    if kind <> 6 then return false
    p = at
    while p + 2 <= at + length
        tag = b[p]
        if tag = 106 or tag = 122 or tag = 123 or tag = 124 then return true
        p = p + 2 + b[p + 1]
    end while
    return false
end function

function Pipe_Lang(b as object, at as integer, length as integer) as string
    p = at
    while p + 2 <= at + length
        tag = b[p]
        size = b[p + 1]
        if p + 2 + size > at + length then exit while
        if tag = 10 and size >= 3 then return LCase(Chr(b[p + 2]) + Chr(b[p + 3]) + Chr(b[p + 4])).Trim()
        p = p + 2 + size
    end while
    return ""
end function

function Pipe_Program(b as object, start as integer) as dynamic
    pmt = -1
    o = start
    n = b.Count() - 188
    while o <= n and pmt < 0
        if b[o] = 71 and Pipe_Pid(b, o) = 0
            s = Pipe_Section(b, o)
            if s >= 0 and b[s] = 0
                last = s + 3 + (b[s + 1] and 15) * 256 + b[s + 2] - 4
                e = s + 8
                while e + 4 <= last and pmt < 0
                    prog = b[e] * 256 + b[e + 1]
                    pid = (b[e + 2] and 31) * 256 + b[e + 3]
                    if prog <> 0 and pid > 0 then pmt = pid
                    e = e + 4
                end while
            end if
        end if
        o = o + 188
    end while
    if pmt < 0 then return invalid
    o = start
    while o <= n
        if b[o] = 71 and Pipe_Pid(b, o) = pmt
            s = Pipe_Section(b, o)
            if s >= 0 and b[s] = 2
                last = s + 3 + (b[s + 1] and 15) * 256 + b[s + 2] - 4
                if last <= o + 188
                    e = s + 12 + (b[s + 10] and 15) * 256 + b[s + 11]
                    video = -1
                    videoKind = 0
                    audios = []
                    while e + 5 <= last
                        kind = b[e]
                        pid = (b[e + 1] and 31) * 256 + b[e + 2]
                        infoLen = (b[e + 3] and 15) * 256 + b[e + 4]
                        if kind = 1 or kind = 2 or kind = 27 or kind = 36
                            if video < 0
                                video = pid
                                videoKind = kind
                            end if
                        else if Pipe_IsAudio(kind, b, e + 5, infoLen)
                            audios.Push({ pid: pid, lang: Pipe_Lang(b, e + 5, infoLen) })
                        end if
                        e = e + 5 + infoLen
                    end while
                    return { pmt: pmt, video: video, videoKind: videoKind, audios: audios }
                end if
            end if
        end if
        o = o + 188
    end while
    return invalid
end function

function Pipe_PtsAt(b as object, o as integer, pid as integer) as double
    if b[o] <> 71 or (b[o + 1] and 64) = 0 then return -1
    if pid >= 0 and Pipe_Pid(b, o) <> pid then return -1
    at = Pipe_Payload(b, o)
    if at < 0 or at + 14 > o + 188 then return -1
    if b[at] <> 0 or b[at + 1] <> 0 or b[at + 2] <> 1 then return -1
    sid = b[at + 3]
    if sid < 192 or sid > 239 then return -1
    if (b[at + 7] and 128) = 0 then return -1
    q = at + 9
    v = CDbl((b[q] \ 2) and 7) * 1073741824.0
    v = v + CDbl(b[q + 1]) * 4194304.0
    v = v + CDbl(b[q + 2] \ 2) * 32768.0
    v = v + CDbl(b[q + 3]) * 128.0
    v = v + CDbl(b[q + 4] \ 2)
    return v
end function

function Pipe_Key(b as object, o as integer) as boolean
    if (b[o + 1] and 64) = 0 then return false
    afc = (b[o + 3] \ 16) and 3
    if (afc = 2 or afc = 3) and b[o + 4] > 0 and (b[o + 5] and 64) <> 0 then return true
    at = Pipe_Payload(b, o)
    if at < 0 or at + 9 > o + 188 then return false
    i = at + 9 + b[at + 8]
    while i + 4 < o + 188
        if b[i] = 0 and b[i + 1] = 0 and b[i + 2] = 1
            nal = b[i + 3]
            if m.videoKind = 27
                if (nal and 31) = 5 or (nal and 31) = 7 then return true
            else if m.videoKind = 36
                hevc = (nal \ 2) and 63
                if hevc = 19 or hevc = 20 or hevc = 32 or hevc = 33 then return true
            else if nal = 179
                return true
            end if
            i = i + 3
        else
            i = i + 1
        end if
    end while
    return false
end function

function Pipe_FirstPts(b as object, start as integer, pid as integer) as double
    o = start
    n = b.Count() - 188
    while o <= n
        v = Pipe_PtsAt(b, o, pid)
        if v >= 0 then return v
        o = o + 188
    end while
    return -1
end function

function Pipe_LastPts(b as object, pid as integer) as double
    start = Pipe_Sync(b)
    if start < 0 then return -1
    best = -1.0
    o = start
    n = b.Count() - 188
    while o <= n
        v = Pipe_PtsAt(b, o, pid)
        if v >= 0 then best = v
        o = o + 188
    end while
    return best
end function

function Pipe_CrcTable() as object
    table = []
    poly = 79764919&
    for i = 0 to 255
        c = (0& + i) * 16777216&
        for k = 0 to 7
            shifted = (c and 2147483647&) * 2&
            if (c and 2147483648&) <> 0&
                c = (shifted or poly) - (shifted and poly)
            else
                c = shifted
            end if
        end for
        table.Push(c and 4294967295&)
    end for
    return table
end function

function Pipe_Crc(b as object, startAt as integer, upto as integer) as longinteger
    crc = 4294967295&
    for i = startAt to upto - 1
        value = 0& + b[i]
        high = (crc \ 16777216&) and 255&
        idx = (high or value) - (high and value)
        moved = (crc and 16777215&) * 256&
        t = m.crcTable[Int(idx)]
        crc = ((moved or t) - (moved and t)) and 4294967295&
    end for
    return crc
end function

sub Pipe_Patch(b as object, o as integer, keep as integer)
    s = Pipe_Section(b, o)
    if s < 0 or b[s] <> 2 then return
    length = (b[s + 1] and 15) * 256 + b[s + 2]
    last = s + 3 + length - 4
    if last + 4 > o + 188 then return
    e = s + 12 + (b[s + 10] and 15) * 256 + b[s + 11]
    rest = []
    audios = []
    while e + 5 <= last
        kind = b[e]
        infoLen = (b[e + 3] and 15) * 256 + b[e + 4]
        size = 5 + infoLen
        if e + size > last then exit while
        entry = []
        for i = 0 to size - 1
            entry.Push(b[e + i])
        end for
        if Pipe_IsAudio(kind, b, e + 5, infoLen)
            audios.Push(entry)
        else
            rest.Append(entry)
        end if
        e = e + size
    end while
    if audios.Count() <= 1 then return
    if keep < 0 or keep >= audios.Count() then keep = 0
    w = s + 12 + (b[s + 10] and 15) * 256 + b[s + 11]
    for each v in rest
        b[w] = v
        w = w + 1
    end for
    for each v in audios[keep]
        b[w] = v
        w = w + 1
    end for
    length = w - (s + 3) + 4
    b[s + 1] = (b[s + 1] and 240) + ((length \ 256) and 15)
    b[s + 2] = length and 255
    crc = Pipe_Crc(b, s, w)
    b[w] = Int((crc \ 16777216&) and 255&)
    b[w + 1] = Int((crc \ 65536&) and 255&)
    b[w + 2] = Int((crc \ 256&) and 255&)
    b[w + 3] = Int(crc and 255&)
    for i = w + 4 to o + 187
        b[i] = 255
    end for
end sub

function Pipe_ReadRequest(c as object) as string
    buf = CreateObject("roByteArray")
    buf[4095] = 0
    text = ""
    clock = CreateObject("roTimespan")
    while clock.TotalMilliseconds() < 3000 and not m.halt
        if c.IsReadable()
            n = c.Receive(buf, 0, 4096)
            if n > 0
                for i = 0 to n - 1
                    text = text + Chr(buf[i])
                end for
                if Instr(1, text, Chr(13) + Chr(10) + Chr(13) + Chr(10)) > 0 or Len(text) > 16384 then return text
            else if n = 0 or not c.eWouldBlock()
                exit while
            end if
        else
            if c.IsException() then exit while
            Pipe_Wait(20)
        end if
    end while
    return text
end function

function Pipe_Query(path as string, name as string) as string
    q = Instr(1, path, "?")
    if q = 0 then return ""
    for each part in Mid(path, q + 1).Split("&")
        eq = Instr(1, part, "=")
        if eq > 0 and Left(part, eq - 1) = name then return Mid(part, eq + 1)
    end for
    return ""
end function

function Pipe_Serve(c as object) as dynamic
    text = Pipe_ReadRequest(c)
    if text = "" then return invalid
    lines = text.Split(Chr(10))
    first = lines[0].Trim().Split(" ")
    method = "GET"
    path = "/"
    if first.Count() > 0 then method = UCase(first[0])
    if first.Count() > 1 then path = first[1]
    base = m.start + 0&
    secs = Val(Pipe_Query(path, "t"))
    if secs > 0 and m.duration > 0
        ratio = secs / m.duration
        if ratio > 0.995 then ratio = 0.995
        base = base + Int(ratio * m.packets) * 188&
    end if
    total = m.size - base
    reqStart = 0&
    hasRange = false
    for i = 1 to lines.Count() - 1
        ln = lines[i].Trim()
        if LCase(Left(ln, 12)) = "range: bytes"
            spec = Mid(ln, 14).Trim()
            dash = Instr(1, spec, "-")
            if dash > 1
                hasRange = true
                reqStart = Pipe_Long(Left(spec, dash - 1))
            end if
        end if
    end for
    if reqStart >= total then reqStart = 0&
    want = base + reqStart
    skip = Int(Val(((want - m.start) mod 188&).ToStr()))
    crlf = Chr(13) + Chr(10)
    head = ""
    if hasRange
        head = "HTTP/1.1 206 Partial Content" + crlf + "Content-Range: bytes " + reqStart.ToStr() + "-" + (total - 1&).ToStr() + "/" + total.ToStr() + crlf
    else
        head = "HTTP/1.1 200 OK" + crlf
    end if
    head = head + "Content-Type: video/MP2T" + crlf + "Accept-Ranges: bytes" + crlf + "Content-Length: " + (total - reqStart).ToStr() + crlf + "Connection: close" + crlf + crlf
    if method = "HEAD"
        Pipe_SendText(c, head)
        return invalid
    end if
    up = Pipe_Open(m.src, "GET", want - skip)
    if up = invalid or up.code <> 206
        if up <> invalid then up.sock.Close()
        Pipe_SendText(c, "HTTP/1.1 502 Bad Gateway" + crlf + "Content-Length: 0" + crlf + "Connection: close" + crlf + crlf)
        Dbg_Log("pipe upstream failed at " + want.ToStr())
        return invalid
    end if
    if not Pipe_SendText(c, head)
        up.sock.Close()
        return invalid
    end if
    Dbg_Log("pipe serve sb=" + base.ToStr() + " range=" + reqStart.ToStr() + " audio=" + m.top.audio.ToStr())
    nextClient = Pipe_Stream(c, up, skip, base > m.start and reqStart = 0)
    up.sock.Close()
    return nextClient
end function

function Pipe_Stream(c as object, up as object, skip as integer, report as boolean) as dynamic
    chunk = 65536
    buf = CreateObject("roByteArray")
    buf[chunk + 188] = 0
    carry = 0
    for i = 0 to up.bodyLen - 1
        if carry >= chunk then exit for
        buf[carry] = up.body[i]
        carry = carry + 1
    end for
    keep = m.top.audio
    hunting = report
    hunted = 0
    idle = CreateObject("roTimespan")
    while not m.halt
        if m.listener.IsReadable()
            other = m.listener.Accept()
            if other <> invalid then return other
        end if
        ended = false
        if carry < chunk
            if up.sock.IsReadable()
                n = up.sock.Receive(buf, carry, chunk - carry)
                if n > 0
                    carry = carry + n
                    idle.Mark()
                else if n = 0 or not up.sock.eWouldBlock()
                    ended = true
                end if
            else if up.sock.IsException()
                ended = true
            else if carry < 188
                if idle.TotalMilliseconds() > 30000 then ended = true
                Pipe_Wait(15)
            end if
        end if
        if carry >= 188 or (ended and carry > 0)
            whole = carry - (carry mod 188)
            if ended then whole = carry
            o = 0
            while o + 188 <= whole
                if buf[o] = 71 and Pipe_Pid(buf, o) = m.pmtPid then Pipe_Patch(buf, o, keep)
                if hunting and buf[o] = 71
                    pid = Pipe_Pid(buf, o)
                    if pid = m.videoPid and Pipe_Key(buf, o)
                        hunting = false
                    else if pid <> 0 and pid <> m.pmtPid
                        buf[o + 1] = (buf[o + 1] and 224) + 31
                        buf[o + 2] = 255
                    end if
                    hunted = hunted + 1
                    if hunted > 12000 then hunting = false
                end if
                if report
                    v = Pipe_PtsAt(buf, o, m.videoPid)
                    if v >= 0 and m.first >= 0
                        diff = v - m.first
                        if diff < 0 then diff = diff + 8589934592.0
                        m.top.landed = diff / 90000.0
                        report = false
                    end if
                end if
                o = o + 188
            end while
            startAt = skip
            skip = 0
            if startAt < whole
                result = Pipe_SendBytes(c, buf, startAt, whole - startAt)
                if type(result) = "roStreamSocket" then return result
                if result = invalid then return invalid
            else
                skip = startAt - whole
            end if
            remain = carry - whole
            for i = 0 to remain - 1
                buf[i] = buf[whole + i]
            end for
            carry = remain
        end if
        if ended then exit while
    end while
    return invalid
end function

function Pipe_SendBytes(c as object, buf as object, startAt as integer, length as integer) as dynamic
    at = startAt
    remain = length
    idle = CreateObject("roTimespan")
    while remain > 0
        if m.halt or c.IsException() then return invalid
        if m.listener.IsReadable()
            other = m.listener.Accept()
            if other <> invalid then return other
        end if
        n = c.Send(buf, at, remain)
        if n > 0
            at = at + n
            remain = remain - n
            idle.Mark()
        else if c.eWouldBlock() or n = 0
            Pipe_Wait(10)
            if idle.TotalMilliseconds() > 20000 then return invalid
        else
            return invalid
        end if
    end while
    return true
end function
