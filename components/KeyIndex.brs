' Where each channel is in the list. A Roku takes about 1 ms to add a name to a
' table, so 16,000 channels froze the screen until the Roku closed the app. Here
' the names are kept as text in 256 blocks ("name, tab, place" lines), which is
' quick to build and to search. The task builds it, not the screen.
function Key_Slot(low as string) as integer
    if m.keyBytes = invalid then m.keyBytes = CreateObject("roByteArray")
    m.keyBytes.FromAsciiString(low)
    n = m.keyBytes.GetCRC32() mod 256
    if n < 0 then n = n + 256
    return n
end function

function Key_Build(keys as object) as object
    lines = []
    for i = 0 to 255
        lines.Push([""])
    end for
    ' From the end, so the last one is found first when a name repeats.
    for i = keys.Count() - 1 to 0 step -1
        low = LCase(keys[i])
        lines[Key_Slot(low)].Push(low + Chr(9) + i.ToStr())
    end for
    slots = []
    for each list in lines
        list.Push("")
        slots.Push(list.Join(Chr(10)))
    end for
    return slots
end function

' Its place, or -1.
function Key_At(key as dynamic) as integer
    if m.keyIndex = invalid or m.keyIndex.Count() = 0 or not IsStr(key) then return -1
    low = LCase(key)
    text = m.keyIndex[Key_Slot(low)]
    p = Instr(1, text, Chr(10) + low + Chr(9))
    if p = 0 then return -1
    p = p + Len(low) + 2
    return Mid(text, p, Instr(p, text, Chr(10)) - p).ToInt()
end function

function Key_Has(key as dynamic) as boolean
    return Key_At(key) >= 0
end function

sub Key_Set(key as string, at as integer)
    if m.keyIndex = invalid or m.keyIndex.Count() = 0 then m.keyIndex = Key_Build([])
    Key_Drop(key)
    low = LCase(key)
    n = Key_Slot(low)
    m.keyIndex[n] = Chr(10) + low + Chr(9) + at.ToStr() + m.keyIndex[n]
end sub

sub Key_Drop(key as string)
    at = Key_At(key)
    if at < 0 then return
    low = LCase(key)
    n = Key_Slot(low)
    m.keyIndex[n] = m.keyIndex[n].Replace(Chr(10) + low + Chr(9) + at.ToStr() + Chr(10), Chr(10))
end sub
