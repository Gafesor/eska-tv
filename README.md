# EsKa TV

App para la tele Roku del mostrador de EsKa. Repite el video del menú sin tocar nada y puede cambiar de video según la hora.

## Cambiar el menú

1. Abre la carpeta `videos` en GitHub y elige **Add file → Upload files**.
2. Sube los archivos nuevos con el mismo nombre: `menu-1.mp4`, `menu-2.mp4` y `menu-3.mp4`. La web de GitHub acepta hasta 25 MB por archivo; los más pesados se suben con git (hasta 100 MB).
3. La tele lo toma sola en unos minutos.

Los videos y sus horarios están en `config.json`. Para tener un menú de mañana y otro de tarde, agrega otra franja con sus horas y sus videos. El repositorio debe ser **público** para que la tele pueda leerlo.

## Instalar la app

Con el modo desarrollador de Roku activo, abre `http://IP-DE-LA-TELE`, entra con el usuario `rokudev` y sube `EsKa-TV.zip`.

En la tele, el botón **OK** muestra la hora, la franja y el estado de la red.

## Volver a empaquetar

```bash
cd app && zip -r ../EsKa-TV.zip manifest source components images
```
