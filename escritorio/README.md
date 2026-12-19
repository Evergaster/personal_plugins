# Escritorio

Accesos directos en el escritorio para Noctalia: un bloque que pinta lo que ya
hay en tu carpeta Escritorio y lo abre al clic. No crea ni modifica archivos:
solo lee la carpeta.

## Que pinta

- **Entradas `.desktop`** de tipo `Application`: su `Name` (localizado segun el
  idioma de Noctalia: `Name[es]`), su `Icon` y su `Exec`, respetando
  `Terminal=true` y `Path=`. Las que traen `Hidden=true` o `NoDisplay=true` se
  omiten.
- **Entradas `.desktop`** de tipo `Link`: su `URL`.
- **Carpetas**: icono de carpeta, se abren con `xdg-open`.
- **Archivos sueltos**: icono por extension, se abren con `xdg-open`.
- Los archivos y carpetas ocultos (`.` al inicio) no se muestran.

La carpeta sale de `XDG_DESKTOP_DIR` en `~/.config/user-dirs.dirs`; si no esta,
usa `~/Escritorio`. La lista se refresca sola cada 3 segundos: si anades o
borras algo en la carpeta, aparece sin tocar nada.

## Requisitos

Ninguno.

## Instalacion

1. Copia la carpeta `escritorio/` a tu directorio de plugins, o anade este repo
   como fuente en **Settings -> Plugins -> Add source**.
2. Activa el plugin `evergaster/escritorio`.
3. Anade el bloque: **Desktop widgets -> Add widget**, tipo
   `evergaster/escritorio:icons`.
4. Colocalo y dale tamano en el editor de widgets de escritorio (suele ir bien
   una tira vertical en el borde izquierdo).

## Ajustes

Propios del bloque, en el inspector del widget de escritorio:

| Clave | Defecto | Descripcion |
| --- | --- | --- |
| `columns` | 1 | Cuantos iconos caben por fila. |
| `icon_size` | 48 | Lado del icono en pixeles logicos. |
| `show_names` | `true` | Pinta el nombre debajo de cada icono. |
| `background` | `false` | Panel translucido detras de la rejilla. |
