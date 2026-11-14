BEGIN;
-- hijos antes que padres, sin CASCADE (TRUNCATE con lista explícita)
TRUNCATE TABLE edan.aprobaciones_edan,edan.dispositivo_sync,edan.edan,edan.edan_importacion_log,edan.edan_localidades,edan.edan_localidades_danos_agricultura,edan.edan_localidades_danos_infra_publica,edan.edan_localidades_danos_pecuario,edan.edan_localidades_danos_viales,edan.edan_localidades_danos_vivienda,edan.edan_localidades_impacto_poblacion,edan.edan_localidades_infra_productiva,edan.edan_localidades_necesidades_humanitarias,edan.edan_localidades_primera_respuesta,edan.edan_localidades_proteccion,edan.edan_localidades_salud_establecimientos,edan.edan_localidades_salud_necesidades,edan.edan_localidades_servicios_basicos,edan.edan_localidades_unidades_educativas,edan.edan_localidades_viviendas,edan.fotografias,edan.registro_borrado,rida.almacen_entrada,rida.almacen_entrada_detalle,rida.almacen_entrega_beneficiario_detalle,rida.almacen_entrega_evidencia_offline,rida.almacen_movimiento,rida.almacen_solicitud,rida.almacen_solicitud_detalle,rida.almacen_stock,rida.aprobaciones_ayuda_humanitaria,rida.aprobaciones_solicitud,rida.bitacora,rida.comando_incidente,rida.contratacion,rida.ejecucion_calculo,rida.ejecucion_calculo_detalle,rida.entrega,rida.entrega_beneficiario,rida.entrega_detalle,rida.evento_rida,rida.familia,rida.formulario_rida,rida.integrante,rida.necesidad,rida.proforma,rida.proveedor,rida.proyecto,rida.requerimiento_umee,rida.solicitud,rida.solicitud_articulo,rida.solicitud_documento,rida.solicitud_evaluacion,rida.ubicacion_familia,rea.reporte_afectacion,rea.reporte_evento,repositorio.documentos,usuarios.sesion,usuarios.auditoria,motor_ia.chunks,motor_ia.documentos,motor_ia.grupo_documentos,motor_ia.grupo_documentos_items,motor_ia.uso_embeddings,motor_ia.uso_llm RESTART IDENTITY;
DELETE FROM usuarios.sesion;
DELETE FROM usuarios.auditoria;
DELETE FROM usuarios.usuario WHERE id_usuario NOT IN (SELECT DISTINCT id_usuario FROM (
   SELECT id_usuario FROM sinb.pronostico_largo_observador
   UNION SELECT id_usuario FROM sinb.pronostico_corto_observador
   UNION SELECT id_usuario FROM sinb.observador_indice
   UNION SELECT id_usuario_subio FROM sinb.indicador_foto    WHERE id_usuario_subio IS NOT NULL
   UNION SELECT id_usuario_subio FROM sinb.pronostico_corto  WHERE id_usuario_subio IS NOT NULL
   UNION SELECT id_usuario_subio FROM sinb.pronostico_largo  WHERE id_usuario_subio IS NOT NULL
   UNION SELECT id_usuario_subio FROM sinb.avisos            WHERE id_usuario_subio IS NOT NULL
   UNION SELECT verificado_por   FROM sinb.verificacion_pronostico WHERE verificado_por IS NOT NULL
   UNION SELECT id_usuario       FROM sinb.registro_borrado  WHERE id_usuario IS NOT NULL
   UNION SELECT creado_por              FROM rida.almacen    WHERE creado_por IS NOT NULL
   UNION SELECT id_responsable_operativo FROM rida.almacen   WHERE id_responsable_operativo IS NOT NULL
 ) x WHERE id_usuario IS NOT NULL
 UNION SELECT id_usuario FROM usuarios.usuario WHERE id_rol = 13
 UNION SELECT id_usuario FROM usuarios.usuario WHERE usuario = 'admin');
COMMIT;
