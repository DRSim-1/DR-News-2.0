# DR News 2.0

Portada local con diez noticias de Colombia y diez internacionales, ordenadas por el número de medios distintos que parecen cubrir el mismo hecho. La edición guardada permite leer titulares y comparar fuentes sin conexión.

## Abrir y usar

1. Conserva los archivos en la misma carpeta. Abre **index.html** con doble clic en un navegador moderno con JavaScript, como Edge.
2. Elige Portada, Colombia o Mundo. Busca por titular o medio. El número de cada noticia indica su posición en la edición original.
3. Pulsa el titular para ir al artículo o el botón con el número de medios para comparar titulares y fechas. **Medios** muestra los resultados de extracción, incluidos los canales sin titulares utilizables.

## Actualizar cuando quieras

En Windows 10 u 11 con Windows PowerShell 5.1, conexión a internet y permiso de escritura en la carpeta, haz doble clic en **Actualizar.cmd**. Espera a que termine. Si tiene éxito abre la nueva portada. Recarga con Ctrl+F5 cualquier pestaña que conserves abierta. El botón Actualizar de la web muestra estas instrucciones y permite recargar el archivo guardado. El navegador no inicia programas locales.

También puedes ejecutar desde PowerShell en esta carpeta

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\actualizar.ps1
```

El parámetro de ejecución afecta solo a ese proceso. Revisa los scripts antes de ejecutarlos. No requiere Python, Node.js, servidor, claves ni paquetes adicionales. No hay tareas programadas. La lectura de artículos externos sí requiere conexión y algunos medios pueden pedir suscripción.

Si falla la red o faltan resultados, revisa los avisos de la consola. Se exigen al menos 20 medios con titulares en cada sección, 10 grupos válidos por sección y 20 enlaces principales distintos. La edición se valida antes de reemplazar **edicion.js**. La copia anterior queda en **.cache/anterior.tmp** tras un reemplazo correcto. Para recuperarla, copia ese archivo sobre edicion.js y recarga la página.

## Fuentes, fechas y selección

- **medios.txt** contiene 30 direcciones por sección en formato sección|medio|URL. Usa co para Colombia y world para Mundo. Incluye El Tiempo, El Espectador, Noticias Caracol, Noticias RCN, BBC Mundo, CNN en Español, Al Jazeera y otros. Para cambiar un canal conserva el formato UTF-8, nombres únicos válidos como nombres de archivo y direcciones HTTPS de confianza.
- **descargar.ps1** y **extraer.ps1** consultan las portadas o canales RSS y toman hasta 60 enlaces con titular por medio. Una consulta fallida cuenta como cero. No se ejecuta JavaScript de esos sitios. La fecha de **consulta** corresponde al cierre de la extracción, según el reloj del equipo.
- **agrupar.ps1** compara las primeras diez palabras útiles de cada titular, normalizando mayúsculas y tildes. Busca combinaciones compartidas de cuatro palabras. Al menos dos deben aparecer en minúsculas en cada titular y superar filtros de palabras genéricas, cargos y términos de contexto. Se intenta evitar que los nombres propios por sí solos formen una noticia. Cada medio aporta a lo sumo un enlace por grupo. Se requieren dos medios o más. Se descartan grupos con enlaces reutilizados o fuerte coincidencia de términos. El orden es por cobertura descendente y, en empates, por la combinación de palabras en orden alfabético. Se consideran hasta 12 candidatos por sección para obtener diez válidos.
- **fechas.ps1** lee pubDate del canal o busca datePublished, article:published_time o publishdate en hasta los tres primeros enlaces de cada grupo cuyo dominio coincide con la portada. Conserva la fecha indicada por la fuente. **Desconocida** significa que no se obtuvo una fecha de publicación válida, incluso si no se consultó ese artículo individualmente. No se sustituye por la fecha de consulta. La fecha corresponde al artículo, no necesariamente al día del hecho.
- Se prefiere como titular principal uno en español con fecha declarada desde hace tres días hasta mañana (margen por husos horarios). Si falta puede elegirse uno sin fecha, marcado como tal. Los enlaces secundarios pueden ser anteriores. **guardar.ps1** valida y guarda la edición.

## Límites

La cobertura es una estimación dentro de esta muestra, no una verificación de los hechos ni un recuento de redacciones independientes. Varios medios pueden reproducir la misma agencia. La coincidencia literal favorece titulares similares y puede dejar fuera sinónimos, traducciones o artículos breves. No hay traducción automática. Los medios en inglés tienen menos posibilidades de coincidir con los de lengua española. Las mayúsculas son una pista imperfecta para reconocer nombres. Dos acontecimientos cercanos pueden mezclarse o un mismo suceso puede aparecer separado. Conviene abrir la comparación antes de citar un recuento.

La clasificación geográfica usa la sección configurada, rutas y filtros parciales de países. Puede incluir información internacional en portadas colombianas. Los cambios de diseño, bloqueos, redirecciones, codificación y páginas dinámicas pueden impedir la extracción o introducir titulares antiguos o incompletos. La herramienta no verifica el texto completo ni resuelve diferencias entre versiones de un hecho.

## Verificación local

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\verificar.ps1
```

Prueba sin conexión sucesos ficticios nuevos, recuento por medio, dos acciones distintas de los mismos protagonistas y una nota de contexto. Comprueba el orden, los enlaces, el formato de las fechas disponibles y el rechazo de una edición incompleta sobre una copia. Para probar la interfaz abre ambas secciones, busca un titular, compara sus fuentes y revisa Medios.

## GitHub Desktop

El proyecto está preparado como carpeta local. Si todavía no tiene repositorio, en GitHub Desktop elige **File → Add local repository**, selecciona esta carpeta y usa la opción de crear un repositorio aquí si aparece. Verifica que la raíz sea la carpeta que contiene index.html y evita crear otra carpeta anidada. Revisa Changes antes de hacer tu primer commit local. No hace falta publicar para usar la aplicación.

Incluye edicion.js si quieres conservar la edición en el historial. **.gitignore** excluye la caché y los temporales. **.gitattributes** conserva los finales de línea de Windows en los scripts. La actualización no utiliza Git ni envía archivos a GitHub.
