# Evidencia PostgreSQL + Flyway — U07

La verificación se hizo en un contenedor PostgreSQL de laboratorio aislado (`u07-postgres-lab`) con volumen persistente. No se conectó a una base ajena al ejercicio ni se eliminó el volumen.

## Aplicación de V2 con filas existentes

1. Arranqué temporalmente con `SPRING_FLYWAY_TARGET=1`: Flyway creó `alumnos` con V1 y el historial mostró `1 | crear alumnos | success=true`.
2. Inserté por HTTP dos alumnos válidos: A001 / Ada Lovelace y G002 / Grace Hopper. Confirmé ambos con `GET /api/v1/alumnos`.
3. Reinicié sin limitar Flyway. Aplicó `V2__nombre_no_vacio.sql`. El historial mostró V1 y V2 exitosas.
4. Las dos filas y la misma tabla siguieron disponibles después de la migración. Actualicé A001 a Ada Byron, reinicié de nuevo y comprobé que el cambio seguía guardado.
5. La consulta a `pg_constraint` confirmó `ck_alumnos_nombre_no_vacio` como `CHECK (length(trim(nombre)) > 0)`. Una inserción directa con nombre de espacios fue rechazada por esa restricción.

V1 se mantuvo sin cambios respecto a la solución de referencia. V2 agrega la restricción con `ALTER TABLE`; no borra ni recrea `alumnos`.

## Caso con filas incompatibles

Para probar el efecto de datos existentes incompatibles, usé una segunda base separada, `academico_incompatible`, dentro del mismo laboratorio. Allí V1 estaba aplicada y añadí una fila cuyo nombre eran tres espacios. Al arrancar sin limitar Flyway, V2 falló con `check constraint ... is violated by some row`; Flyway revirtió el cambio de esquema y la aplicación no inició.

Después del fallo, el historial de esa base seguía únicamente en V1, no existía la restricción nueva y la fila incompatible permanecía. En una base real, primero se debe corregir o depurar explícitamente esos datos mediante un proceso acordado (idealmente una migración de datos previa, revisada y respaldada); después se aplica la restricción en una migración nueva. No se debe editar V1 ni borrar/recrear la tabla.

La base incompatible fue un caso de prueba separado. La base principal del laboratorio conservó sus dos alumnos y V1/V2 exitosas.
