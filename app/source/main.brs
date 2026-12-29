sub Main()
    pantalla = CreateObject("roSGScreen")
    puerto = CreateObject("roMessagePort")
    pantalla.setMessagePort(puerto)
    pantalla.CreateScene("MenuScene")
    pantalla.show()

    while true
        mensaje = wait(0, puerto)
        if type(mensaje) = "roSGScreenEvent" and mensaje.isScreenClosed() then return
    end while
end sub
