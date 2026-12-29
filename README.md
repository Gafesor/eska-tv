# EsKa TV

App para la tele Roku del mostrador de EsKa. Repite el video del menú sin tocar nada y cambia entre mañana y tarde.

## Cambiar el menú

1. Abre la carpeta `videos` en GitHub y elige **Add file → Upload files**.
2. Sube el archivo nuevo con el mismo nombre: `manana.mp4` o `tarde.mp4`.
3. La tele lo toma sola en unos minutos.

Los horarios están en `config.json`. El repositorio debe ser **público** para que la tele pueda leerlo.

## Instalar la app

Con el modo desarrollador de Roku activo, abre `http://IP-DE-LA-TELE`, entra con el usuario `rokudev` y sube `EsKa-TV.zip`.

En la tele, el botón **OK** muestra la hora, la franja y el estado de la red.

## Volver a empaquetar

```bash
cd app && zip -r ../EsKa-TV.zip manifest source components images
```
