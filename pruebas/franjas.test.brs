sub Main()
    m.fallas = 0
    c = ParseJson(ReadAsciiFile("pkg:/config.ejemplo.json"))
    revisar("10:00 manana", ElegirFranja(c, 600).videos[0], "https://EJEMPLO/manana.mp4")
    revisar("14:59 manana", ElegirFranja(c, 899).videos[0], "https://EJEMPLO/manana.mp4")
    revisar("15:00 tarde", ElegirFranja(c, 900).videos[0], "https://EJEMPLO/tarde.mp4")
    revisar("23:59 tarde", ElegirFranja(c, 1439).videos[0], "https://EJEMPLO/tarde.mp4")
    revisar("00:00 manana", ElegirFranja(c, 0).videos[0], "https://EJEMPLO/manana.mp4")
    noche = { desde: "20:00", hasta: "02:00" }
    revisar("cruza 01:00", FranjaActiva(noche, 60), true)
    revisar("cruza 12:00", FranjaActiva(noche, 720), false)
    solo = { franjas: [{ desde: "08:00", hasta: "09:00", videos: ["x"] }] }
    revisar("respaldo", ElegirFranja(solo, 1200).videos[0], "x")
    revisar("invalid", EsConfigValida(invalid), false)
    revisar("vacia", EsConfigValida({ franjas: [] }), false)
    revisar("sin videos", EsConfigValida({ franjas: [{ videos: [] }] }), false)
    revisar("hora mala", MinutosDeHora("tarde"), -1)
    revisar("lista videos", VideosDeConfig(c).count(), 2)
    revisar("sin repetir", VideosDeConfig({ franjas: [{ videos: ["a", "A", "a"] }, { videos: ["a"] }] }).count(), 2)
    revisar("lista invalida", VideosDeConfig(invalid).count(), 0)
    a = "https://EJEMPLO/manana.mp4"
    t = "https://EJEMPLO/tarde.mp4"
    unoSolo = {}
    unoSolo[a] = "x"
    dos = {}
    dos[a] = "x"
    dos[t] = "y"
    revisar("un video, de tarde", ElegirFranjaLista(c, 1000, unoSolo).videos[0], a)
    revisar("dos videos, de tarde", ElegirFranjaLista(c, 1000, dos).videos[0], t)
    revisar("ninguno listo", ElegirFranjaLista(c, 1000, {}), invalid)
    real = ParseJson(ReadAsciiFile("pkg:/config.json"))
    revisar("config publicada", VideosDeConfig(real).count(), 3)
    revisar("orden publicado", Right(ElegirFranja(real, 1200).videos[2], 10), "menu-3.mp4")
    if m.fallas = 0 then print "TODO BIEN" else print "FALLAS: "; m.fallas
end sub

sub revisar(nombre, real, esperado)
    if real = esperado
        print "ok "; nombre
    else
        m.fallas = m.fallas + 1
        print "FALLA "; nombre; " -> "; real
    end if
end sub
