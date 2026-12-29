sub init()
    m.top.backgroundUri = ""
    m.top.backgroundColor = "0x2E2622FF"
    m.video = m.top.findNode("video")
    m.info = m.top.findNode("info")
    m.infoTexto = m.top.findNode("infoTexto")
    m.config = invalid
    m.nombreFranja = "ninguna"
    m.listaActual = ""
    m.revisionesSinVideo = 0
    m.usarInternet = false

    m.video.setCertificatesFile("common:/certs/ca-bundle.crt")
    m.video.initClientCertificates()
    m.video.observeField("state", "alCambiarVideo")

    m.tarea = CreateObject("roSGNode", "ConfigTask")
    m.tarea.observeField("texto", "alLlegarConfig")
    m.tarea.observeField("listos", "alLlegarVideos")
    m.tarea.control = "RUN"

    m.reloj = m.top.findNode("reloj")
    m.reloj.observeField("fire", "revisar")
    m.reloj.control = "start"

    m.top.setFocus(true)
end sub

sub alLlegarVideos()
    m.usarInternet = false
    actualizarVideo(false)
end sub

sub alLlegarConfig()
    nueva = ParseJson(m.tarea.texto)
    if not EsConfigValida(nueva) then return
    m.config = nueva
    actualizarVideo(false)
end sub

' Cada 15 segundos: cambia de franja si ya toca y reinicia el video
' si lleva alrededor de un minuto sin reproducir.
sub revisar()
    if m.video.state = "playing"
        m.revisionesSinVideo = 0
    else
        m.revisionesSinVideo = m.revisionesSinVideo + 1
    end if

    reiniciar = m.revisionesSinVideo >= 4
    if reiniciar then m.revisionesSinVideo = 0
    actualizarVideo(reiniciar)
    if m.info.visible then escribirInfo()
end sub

sub actualizarVideo(forzar as boolean)
    if m.config = invalid then return
    ahora = CreateObject("roDateTime")
    ahora.toLocalTime()
    listos = m.tarea.listos
    franja = ElegirFranjaLista(m.config, ahora.getHours() * 60 + ahora.getMinutes(), listos)
    if franja = invalid then return

    fuentes = []
    for each url in franja.videos
        if m.usarInternet then fuentes.push(url) else fuentes.push(listos[url])
    end for

    lista = FormatJson(fuentes)
    if lista = m.listaActual and not forzar then return
    m.listaActual = lista
    m.nombreFranja = "sin nombre"
    if GetInterface(franja.nombre, "ifString") <> invalid then m.nombreFranja = franja.nombre

    contenido = CreateObject("roSGNode", "ContentNode")
    for each fuente in fuentes
        elemento = contenido.createChild("ContentNode")
        elemento.url = fuente
        elemento.streamFormat = "mp4"
    end for

    m.video.control = "stop"
    m.video.contentIsPlaylist = true
    m.video.loop = true
    m.video.content = contenido
    m.video.control = "play"
end sub

sub alCambiarVideo()
    estado = m.video.state
    if estado = "playing"
        m.video.visible = true
        m.revisionesSinVideo = 0
    else if estado = "error"
        ' Se ve la marca mientras el reloj vuelve a intentarlo.
        ' Si fallo la copia guardada, prueba directo de internet.
        m.video.visible = false
        m.usarInternet = not m.usarInternet
    else if estado = "finished"
        actualizarVideo(true)
    end if
end sub

sub escribirInfo()
    ahora = CreateObject("roDateTime")
    ahora.toLocalTime()
    minutos = ahora.getMinutes().toStr()
    if minutos.len() = 1 then minutos = "0" + minutos
    salto = chr(10)
    texto = "EsKa TV 1.1" + salto
    texto = texto + "Hora de la tele: " + ahora.getHours().toStr() + ":" + minutos + salto
    texto = texto + "Franja: " + m.nombreFranja + salto
    texto = texto + "Video: " + m.video.state + "   Red: " + m.tarea.estado
    m.infoTexto.text = texto
end sub

function onKeyEvent(tecla as string, presionada as boolean) as boolean
    if not presionada then return false
    if tecla = "OK"
        escribirInfo()
        m.info.visible = not m.info.visible
        return true
    end if
    return false
end function
