sub init()
    m.top.functionName = "vigilar"
end sub

' Cada 5 minutos revisa la configuracion y si algun video cambio.
' Guarda la ultima configuracion buena y los videos en la tele, para no
' gastar internet en cada vuelta y aguantar un corte de red.
sub vigilar()
    if UrlConfig() = ""
        m.top.estado = "sin videos conectados"
        return
    end if

    m.registro = CreateObject("roRegistrySection", "eska")
    m.archivos = CreateObject("roFileSystem")
    m.listos = {}
    m.listos.setModeCaseSensitive()
    m.porBorrar = []

    if m.registro.exists("config")
        m.top.texto = m.registro.read("config")
        publicarGuardados(ParseJson(m.top.texto))
    end if

    espera = 30000
    while true
        for each ruta in m.porBorrar
            m.archivos.delete(ruta)
        end for
        m.porBorrar = []

        respuesta = descargarTexto(UrlConfig())
        enLinea = EsConfigValida(ParseJson(respuesta))
        if enLinea and respuesta <> m.top.texto
            m.top.texto = respuesta
            m.registro.write("config", respuesta)
            m.registro.flush()
        end if

        completos = false
        if enLinea then completos = sincronizarVideos(ParseJson(respuesta))

        if enLinea and completos
            m.top.estado = "en linea"
            espera = 30000
            sleep(300000)
        else if enLinea
            ' Espera cada vez mas (hasta 30 minutos) para no gastar internet
            ' bajando una y otra vez un video que no se pudo guardar.
            m.top.estado = "video incompleto"
            sleep(espera)
            espera = espera * 2
            if espera > 1800000 then espera = 1800000
        else
            m.top.estado = "sin conexion"
            sleep(30000)
        end if
    end while
end sub

' Al encender, usa lo que ya este guardado aunque no haya internet.
sub publicarGuardados(config as dynamic)
    for each url in VideosDeConfig(config)
        ruta = rutaGuardada(url)
        if ruta <> "" then m.listos[url] = ruta
    end for
    m.top.listos = m.listos
end sub

function sincronizarVideos(config as dynamic) as boolean
    completos = true
    for each url in VideosDeConfig(config)
        anterior = rutaGuardada(url)
        marca = marcaDelVideo(url)
        if marca = ""
            completos = false
        else
            ruta = "cachefs:/" + huella(url + marca) + ".mp4"
            if ruta <> anterior
                m.top.estado = "descargando video"
                if descargarArchivo(url, ruta)
                    m.registro.write(huella(url), ruta)
                    m.registro.flush()
                    m.listos[url] = ruta
                    if anterior <> "" then m.porBorrar.push(anterior)
                else
                    completos = false
                    m.archivos.delete(ruta)
                    ' Sin copia guardada, se reproduce directo de internet.
                    if anterior = "" then m.listos[url] = url
                end if
                m.top.listos = m.listos
            else if m.listos[url] <> ruta
                m.listos[url] = ruta
                m.top.listos = m.listos
            end if
        end if
    end for
    return completos
end function

function rutaGuardada(url as string) as string
    clave = huella(url)
    if not m.registro.exists(clave) then return ""
    ruta = m.registro.read(clave)
    if m.archivos.exists(ruta) then return ruta
    return ""
end function

function huella(texto as string) as string
    bytes = CreateObject("roByteArray")
    bytes.fromAsciiString(texto)
    resumen = CreateObject("roEVPDigest")
    resumen.setup("md5")
    return resumen.process(bytes)
end function

' Identifica la version del archivo sin descargarlo.
function marcaDelVideo(url as string) as string
    puerto = CreateObject("roMessagePort")
    peticion = nuevaPeticion(url, puerto)
    if not peticion.asyncHead() then return ""
    mensaje = wait(15000, puerto)
    if type(mensaje) <> "roUrlEvent"
        peticion.asyncCancel()
        return ""
    end if
    if mensaje.getResponseCode() <> 200 then return ""
    datos = mensaje.getResponseHeaders()
    for each nombre in ["etag", "last-modified", "content-length"]
        if datos[nombre] <> invalid then return datos[nombre]
    end for
    return "sin-marca"
end function

function descargarArchivo(url as string, ruta as string) as boolean
    puerto = CreateObject("roMessagePort")
    peticion = nuevaPeticion(url, puerto)
    if not peticion.asyncGetToFile(ruta) then return false
    mensaje = wait(900000, puerto)
    if type(mensaje) <> "roUrlEvent"
        peticion.asyncCancel()
        return false
    end if
    return mensaje.getResponseCode() = 200 and m.archivos.exists(ruta)
end function

function descargarTexto(url as string) as string
    puerto = CreateObject("roMessagePort")
    peticion = nuevaPeticion(url, puerto)
    if not peticion.asyncGetToString() then return ""
    mensaje = wait(15000, puerto)
    if type(mensaje) <> "roUrlEvent"
        peticion.asyncCancel()
        return ""
    end if
    if mensaje.getResponseCode() <> 200 then return ""
    return mensaje.getString()
end function

function nuevaPeticion(url as string, puerto as object) as object
    peticion = CreateObject("roUrlTransfer")
    peticion.setMessagePort(puerto)
    peticion.setCertificatesFile("common:/certs/ca-bundle.crt")
    peticion.initClientCertificates()
    peticion.setUrl(url)
    return peticion
end function
