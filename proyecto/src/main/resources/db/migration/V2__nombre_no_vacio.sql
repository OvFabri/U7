-- Añade una regla al esquema sin recrear la tabla ni reescribir V1.
ALTER TABLE alumnos
    ADD CONSTRAINT ck_alumnos_nombre_no_vacio
    CHECK (LENGTH(TRIM(nombre)) > 0);
