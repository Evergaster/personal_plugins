# Acceso Directo

Accesos directos en el escritorio para Noctalia: **un bloque por acceso**. Cada
bloque pinta un icono de lo que ya hay en tu carpeta Escritorio y lo abre al
clic; se anaden desde el editor de escritorio como cualquier widget y se
colocan por separado. No crea ni modifica archivos: solo lee la carpeta.

## Que pinta

El ajuste **Acceso** de cada bloque elige a que entrada de la carpeta apunta:

- **Entradas `.desktop`** de tipo `Application`: su `Name` (localizado segun el
  idioma de Noctalia: `Name[es]`), su `Icon` y su `Exec`, respetando
  `Terminal=true` y `Path=`. Las que traen `Hidden=true` o `NoDisplay=true` se
  omiten.
- **Entradas `.desktop`** de tipo `Link`: su `URL`.
- **Carpetas**: icono de carpeta, se abren con `xdg-open`.
- **Archivos sueltos**: icono por extension, se abren con `xdg-open`.
- Los archivos y carpetas ocultos (`.` al inicio) no se muestran.

Se acepta el nombre del archivo (`Fortnite.desktop`, `Concat`), el nombre
visible (`ATK HUB`, `Rocket League`), una ruta completa, o un trozo de
cualquiera de los dos si solo lo comparte una entrada.

**Sin elegir acceso** (Acceso vacio) el bloque muestra la lista de lo que hay en
la carpeta: cada fila abre su acceso y la lista sirve de guia para copiar el
nombre al ajuste. Si el nombre no existe o es ambiguo, lo dice en el propio
bloque.

La carpeta sale de `XDG_DESKTOP_DIR` en `~/.config/user-dirs.dirs`; si no esta,
usa `~/Escritorio`. La lista se refresca sola cada 3 segundos: si anades o
borras algo en la carpeta, se ve sin tocar nada.

## Requisitos

Ninguno.

## Instalacion

1. Copia la carpeta `escritorio/` a tu directorio de plugins, o anade este repo
   como fuente en **Settings -> Plugins -> Add source**.
2. Activa el plugin `evergaster/escritorio`.
3. Anade un bloque por cada acceso que quieras: **Desktop widgets -> Add widget**,
   tipo `evergaster/escritorio:icons`. Colocalo y dale tamano en el editor.
4. En los ajustes del bloque escribe en **Acceso** el nombre de su entrada
   (`Fortnite.desktop`, `Concat`, `ATK HUB`...).

## Ajustes

Propios del bloque, en el inspector del widget de escritorio:

| Clave | Defecto | Descripcion |
| --- | --- | --- |
| `target` | vacio | Acceso: nombre del archivo o carpeta, nombre visible, ruta, o un trozo unico. Vacio = lista los accesos disponibles. |
| `icon_size` | 48 | Lado del icono en pixeles logicos. |
| `show_name` | `true` | Pinta el nombre debajo del icono. |
