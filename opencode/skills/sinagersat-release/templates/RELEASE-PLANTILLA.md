---
formato: sinagersat-release
version_manifest: 1
release: v0.0.0
base_commit: 5635888
nuevo_commit: <sha o tag>
rama: despliegue
fecha: AAAA-MM-DD
autor: <nombre>
resumen: <una línea>
tipo: [codigo]
migraciones: []
dependencias: { cambios: ningunos, requiere_pip_install: no }
entorno: { nuevas: [], renombradas: [] }
contrato: { rompe: no, rutas_nuevas: [], rutas_eliminadas: [], campos_renombrados: [], clientes_afectados: [] }
datos: { backfill_requerido: no }
verificacion:
  - get: /api/v1/shared/departamentos
    espera: "HTTP 200 y 9 elementos"
rollback: { procedimiento: "git checkout <base> + pg_restore del backup", pierde_datos: no }
---

# Release v0.0.0 — <título>

## 1. Qué cambia (en lenguaje de negocio, no de código)
-

## 2. Por qué (contexto para quien aplica a las 8 de la noche)
-

## 3. Cómo lo probaste en desarrollo (y qué valores salieron)
-

## 4. Qué tengo que mirar en producción después de aplicar
- [ ] endpoint concreto → valor esperado
- [ ] pantalla/app cliente que consume el cambio
- [ ] datos: algo que deba aparecer/regenerarse

## 5. Si esto sale mal, ¿qué se pierde al volver a la versión anterior?
-

## 6. Lo que NO está en este paquete (y que yo creía incluido)
- (llenar obliga a pensar: migraciones hechas a mano en la BD de dev, dependencias
   instaladas con `pip install` suelto, variables que solo existen en el `.env` de dev)
