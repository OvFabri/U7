# Unidad 07 — Persistencia con PostgreSQL, JPA y Flyway

El proyecto parte de `U07_inicio`; comparé la solución del profesor y conservé el contrato HTTP. Añadí Spring Data JPA, el adaptador `AlumnoJpaAdapter`, entidad JPA, configuración externa de conexión, transacciones y las migraciones Flyway. El adaptador en memoria queda disponible fuera del perfil `jpa`.

## Reto de migración

`V1__crear_alumnos.sql` se dejó intacta. El reto está en `V2__nombre_no_vacio.sql`, que agrega `ck_alumnos_nombre_no_vacio` con `ALTER TABLE` y verifica que el nombre tenga contenido después de `TRIM`.

Probé V2 después de guardar dos alumnos con V1. Flyway agregó la regla, conservó la tabla y las filas, y los registros siguieron disponibles tras reiniciar la aplicación. También probé en una base separada una fila incompatible: V2 falló y PostgreSQL revirtió el cambio; la base quedó con su fila y el historial en V1. La evidencia explica cómo resolver ese caso sin reescribir V1 ni recrear la tabla.

## Evidencias y ejecución

- `evidencia/pruebas-maven.txt`: 4 pruebas pasan con H2 para verificar el contexto y el mapeo JPA.
- `evidencia/postgres-flyway.md`: historial, restricción nueva, conservación de filas y escenario incompatible.
- `evidencia/api-persistencia.txt`: altas, actualización y consulta después de reinicios.
- `proyecto/compose.yaml`: PostgreSQL 17 de laboratorio con volumen persistente.
- `proyecto/src/main/resources/db/migration/`: V1 original y V2 del reto.

Si usas Docker Compose, desde `proyecto` ejecuta `docker compose up -d` y luego `./mvnw spring-boot:run`. La URL predeterminada es `jdbc:postgresql://localhost:5432/academico`; las variables `DB_URL`, `DB_USER` y `DB_PASSWORD` permiten configurarla desde el entorno.

En este equipo usé Podman porque el socket de Docker no tenía permisos disponibles. El contenedor de laboratorio quedó detenido, con su volumen preservado; si quieres retomar ese mismo laboratorio ejecuta `podman start u07-postgres-lab`. Para una instalación nueva también puedes levantar el servicio con el `compose.yaml` incluido.

Adjunta `U07-entrega.zip` a la tarea de Teams de la unidad 7.
