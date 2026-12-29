' Convierte "HH:MM" en minutos desde medianoche. Devuelve -1 si no es valida.
function MinutosDeHora(texto as dynamic) as integer
    if GetInterface(texto, "ifString") = invalid then return -1
    partes = texto.split(":")
    if partes.count() <> 2 then return -1
    hora = partes[0].toInt()
    minuto = partes[1].toInt()
    if hora < 0 or hora > 24 or minuto < 0 or minuto > 59 then return -1
    return hora * 60 + minuto
end function

' Una franja puede cruzar la medianoche (de 20:00 a 02:00).
function FranjaActiva(franja as object, minutos as integer) as boolean
    desde = MinutosDeHora(franja.desde)
    hasta = MinutosDeHora(franja.hasta)
    if desde < 0 or hasta < 0 then return false
    if desde <= hasta then return minutos >= desde and minutos < hasta
    return minutos >= desde or minutos < hasta
end function

function EsConfigValida(config as dynamic) as boolean
    if GetInterface(config, "ifAssociativeArray") = invalid then return false
    if GetInterface(config.franjas, "ifArray") = invalid then return false
    for each franja in config.franjas
        if GetInterface(franja, "ifAssociativeArray") <> invalid
            if GetInterface(franja.videos, "ifArray") <> invalid
                if franja.videos.count() > 0 then return true
            end if
        end if
    end for
    return false
end function

' Primera franja con videos que toca a esta hora. Si ninguna toca,
' usa la primera que tenga videos para no dejar la pantalla vacia.
function ElegirFranja(config as dynamic, minutos as integer) as object
    if not EsConfigValida(config) then return invalid
    respaldo = invalid
    for each franja in config.franjas
        if GetInterface(franja, "ifAssociativeArray") <> invalid
            if GetInterface(franja.videos, "ifArray") <> invalid
                if franja.videos.count() > 0
                    if FranjaActiva(franja, minutos) then return franja
                    if respaldo = invalid then respaldo = franja
                end if
            end if
        end if
    end for
    return respaldo
end function

function EstaLista(franja as object, listos as object) as boolean
    for each url in franja.videos
        if GetInterface(url, "ifString") = invalid then return false
        if not listos.doesExist(url) then return false
    end for
    return true
end function

' La franja que toca, si sus videos ya estan listos; si no, otra que si
' los tenga. Asi basta con subir un solo video para todo el dia.
function ElegirFranjaLista(config as dynamic, minutos as integer, listos as dynamic) as object
    franja = ElegirFranja(config, minutos)
    if franja = invalid or listos = invalid then return invalid
    if EstaLista(franja, listos) then return franja
    for each otra in config.franjas
        if GetInterface(otra, "ifAssociativeArray") <> invalid
            if GetInterface(otra.videos, "ifArray") <> invalid
                if otra.videos.count() > 0
                    if EstaLista(otra, listos) then return otra
                end if
            end if
        end if
    end for
    return invalid
end function

' Todos los videos de la configuracion, sin repetir.
function VideosDeConfig(config as dynamic) as object
    videos = []
    if not EsConfigValida(config) then return videos
    vistos = {}
    vistos.setModeCaseSensitive()
    for each franja in config.franjas
        if GetInterface(franja, "ifAssociativeArray") <> invalid
            if GetInterface(franja.videos, "ifArray") <> invalid
                for each url in franja.videos
                    if GetInterface(url, "ifString") <> invalid
                        if not vistos.doesExist(url)
                            vistos[url] = true
                            videos.push(url)
                        end if
                    end if
                end for
            end if
        end if
    end for
    return videos
end function
