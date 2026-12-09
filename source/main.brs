sub Main(args as dynamic)
    screen = CreateObject("roSGScreen")
    port = CreateObject("roMessagePort")
    screen.SetMessagePort(port)

    lang = UiLanguage()
    table = {}
    if lang <> "es"
        parsed = ParseJson(ReadAsciiFile("pkg:/locale/" + lang + ".json"))
        if type(parsed) = "roAssociativeArray" then table = parsed
    end if
    screen.getGlobalNode().addFields({ uiLang: lang, i18n: table })

    sceneName = "MainScene"
    model = UCase(CreateObject("roDeviceInfo").GetModel())
    for each old in ["5000X", "6000X", "4200X", "3600X", "3700X", "3710X", "3800X", "3810X", "3811X", "3900X", "3910X"]
        if model = old then sceneName = "MainSceneBase"
    end for
    scene = screen.CreateScene(sceneName)
    if scene = invalid then scene = screen.CreateScene("MainSceneBase")
    scene.observeField("exitApp", port)
    screen.Show()

    if type(args) = "roAssociativeArray" and args.addon_url <> invalid
        scene.externalInput = args
    end if
    if type(args) = "roAssociativeArray" and args.contentId <> invalid
        scene.deepLink = { contentId: args.contentId, mediaType: args.mediaType }
    end if

    input = CreateObject("roInput")
    input.SetMessagePort(port)
    memMon = CreateObject("roAppMemoryMonitor")
    if memMon <> invalid
        memMon.SetMessagePort(port)
        memMon.EnableMemoryWarningEvent(true)
    end if
    devInfo = CreateObject("roDeviceInfo")
    devInfo.SetMessagePort(port)
    devInfo.EnableLowGeneralMemoryEvent(true)

    while true
        msg = wait(0, port)
        msgType = type(msg)
        if msgType = "roSGScreenEvent"
            if msg.IsScreenClosed() then return
        else if msgType = "roSGNodeEvent"
            if msg.getField() = "exitApp" and msg.getData() = true then return
        else if msgType = "roAppMemoryNotificationEvent" or msgType = "roDeviceInfoEvent"
            scene.memWarning = true
        else if msgType = "roInputEvent"
            info = msg.GetInfo()
            if info <> invalid and info.contentId <> invalid
                scene.deepLink = { contentId: info.contentId, mediaType: info.mediaType }
            else if info <> invalid
                scene.externalInput = info
            end if
        end if
    end while
end sub

function UiLanguage() as string
    choice = "auto"
    section = CreateObject("roRegistrySection", "nuviotv")
    if section.Exists("settings")
        saved = ParseJson(section.Read("settings"))
        if type(saved) = "roAssociativeArray"
            value = saved["uiLang"]
            if value <> invalid and GetInterface(value, "ifString") <> invalid then choice = value
        end if
    end if
    codes = ["es", "en", "pt", "fr", "de", "it", "nl", "pl", "tr", "ro", "cs", "hu"]
    locale = LCase(Left(CreateObject("roDeviceInfo").GetCurrentLocale(), 2))
    found = "en"
    for each c in codes
        if c = locale then found = c
    end for
    for each c in codes
        if c = choice then found = c
    end for
    return found
end function
