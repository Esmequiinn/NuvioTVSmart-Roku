sub init()
    m.heading = m.top.findNode("heading")
    m.sub = m.top.findNode("sub")
    m.infoText = m.top.findNode("infoText")
    m.logTitle = m.top.findNode("logTitle")
    m.logCount = m.top.findNode("logCount")
    m.linesGroup = m.top.findNode("lines")
    m.empty = m.top.findNode("empty")
    m.help = m.top.findNode("help")
    m.heading.text = L("Diagnóstico")
    m.sub.text = L("Información para reportar problemas. Solo se lee cuando abres esta pantalla, así que no gasta memoria ni procesador mientras usas la app.")
    m.rows = []
    for i = 0 to 23
        lbl = m.linesGroup.createChild("Label")
        lbl.translation = [0, i * 30]
        lbl.width = 1014
        lbl.height = 30
        lbl.font = "font:SmallestSystemFont"
        m.rows.Push(lbl)
    end for
    m.onlyErrors = false
    m.first = 0
    m.all = []
    m.shown = []
    Diag_Load()
end sub

sub onInfo()
    lines = []
    for each pair in m.top.info
        if type(pair) = "roArray" and pair.Count() > 1
            lines.Push(Str_Of(pair[0]) + ": " + Str_Of(pair[1]))
        end if
    end for
    m.infoText.text = lines.Join(Chr(10))
    url = Net_ServerUrl()
    tips = L("Arriba/Abajo: moverte  ·  Retroceder/Adelantar: una página  ·  OK: solo errores o todo  ·  Play: actualizar  ·  Atrás: salir")
    if url <> "" then tips = tips + "  ·  " + L("Log completo desde el celular: ") + url + "/log"
    m.help.text = tips
end sub

sub Diag_Load()
    text = ReadAsciiFile("cachefs:/nuvio_debug.log")
    parts = text.Split(Chr(10))
    m.all = []
    i = parts.Count() - 1
    while i >= 0 and m.all.Count() < 400
        line = parts[i].Trim()
        if line <> "" then m.all.Push(line)
        i = i - 1
    end while
    Diag_Filter()
end sub

function Diag_IsError(line as string) as boolean
    low = LCase(line)
    for each word in ["error", "fail", "crash", "exception", "timeout", "slow ", "invalid", "memoria", "memory", " 404", " 500", " 403"]
        if Instr(1, low, word) > 0 then return true
    end for
    return false
end function

sub Diag_Filter()
    m.shown = []
    for each line in m.all
        if not m.onlyErrors or Diag_IsError(line) then m.shown.Push(line)
    end for
    m.first = 0
    if m.onlyErrors
        m.logTitle.text = L("Solo errores y avisos (lo más nuevo arriba)")
    else
        m.logTitle.text = L("Registro (lo más nuevo arriba)")
    end if
    m.logCount.text = m.shown.Count().ToStr() + " " + L("líneas")
    m.empty.text = L("Todavía no hay nada registrado.")
    if m.onlyErrors then m.empty.text = L("No hay errores registrados. Si algo falla, vuelve a abrir esta pantalla.")
    Diag_Paint()
end sub

sub Diag_Paint()
    m.empty.visible = m.shown.Count() = 0
    for i = 0 to m.rows.Count() - 1
        lbl = m.rows[i]
        k = m.first + i
        if k < m.shown.Count()
            lbl.text = m.shown[k]
            if Diag_IsError(m.shown[k]) then lbl.color = "0xFF8A80FF" else lbl.color = "0xD6D6E0FF"
            lbl.visible = true
        else
            lbl.visible = false
        end if
    end for
end sub

sub Diag_Move(delta as integer)
    last = m.shown.Count() - m.rows.Count()
    if last < 0 then last = 0
    m.first = m.first + delta
    if m.first > last then m.first = last
    if m.first < 0 then m.first = 0
    Diag_Paint()
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if not press then return true
    if key = "back"
        m.top.closed = true
    else if key = "up"
        Diag_Move(-1)
    else if key = "down"
        Diag_Move(1)
    else if key = "rewind" or key = "left"
        Diag_Move(-m.rows.Count())
    else if key = "fastforward" or key = "right"
        Diag_Move(m.rows.Count())
    else if key = "OK"
        m.onlyErrors = not m.onlyErrors
        Diag_Filter()
    else if key = "play"
        Diag_Load()
    end if
    return true
end function
