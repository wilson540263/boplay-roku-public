# Checklist de Publicación Roku - BOPlay TV7

## Código / paquete
- [ ] `manifest` con versión correcta (`major/minor/build`).
- [ ] Assets de paquete presentes (`images/*`).
- [ ] No hay llamadas a endpoints locales (`127.0.0.1`) en release.
- [ ] Backend URL de producción configurada en `source/main.brs`.
- [ ] ZIP generado con raíz correcta (`manifest`, `source/`, `components/`, `images/`).

## Legal / Store
- [ ] Privacy Policy publicada y accesible por URL pública.
- [ ] Support URL y email de soporte válidos.
- [ ] Metadata completa en portal Roku.
- [ ] Capturas y arte de tienda cargados según requisitos actuales del portal.

## Operación
- [ ] Prueba en al menos 1 Roku HD y 1 Roku FHD.
- [ ] Inicio/reproducción/stop sin errores.
- [ ] Heartbeat y cierre de sesión validados en backend.
- [ ] Validación de latencia y estabilidad al cambio de canal.

## Certificación
- [ ] Verificar cumplimiento de políticas de contenido/licenciamiento.
- [ ] Corregir issues reportados por revisión de Roku (si aparecen).
