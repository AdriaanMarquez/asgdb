USE videojuegos;

-- ============================================================================
-- BLOQUE 1: PROCEDIMIENTOS ALMACENADOS BÁSICOS (Ejercicios 1 - 5)
-- ============================================================================

-- Ejercicio 1: Obtener los videojuegos que pertenecen al género MOBA.
DROP PROCEDURE IF EXISTS obtenerJuegosMoba;
DELIMITER $$
CREATE PROCEDURE obtenerJuegosMoba()
BEGIN
    SELECT j.id_juego, j.nombre_juego, g.nombre_genero
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    WHERE g.nombre_genero = 'MOBA';
END $$
DELIMITER ;

-- Ejercicio 2: Obtener los videojuegos desarrollados por Supercell.
DROP PROCEDURE IF EXISTS obtenerJuegosSupercell;
DELIMITER $$
CREATE PROCEDURE obtenerJuegosSupercell()
BEGIN
    SELECT j.id_juego, j.nombre_juego, d.nombre_desarrollador
    FROM juego j
    INNER JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    INNER JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    WHERE d.nombre_desarrollador = 'Supercell';
END $$
DELIMITER ;

-- Ejercicio 3: Obtener el nombre de los videojuegos y el género de los juegos
-- publicados en la plataforma 'PlayStation'.
DROP PROCEDURE IF EXISTS obtenerJuegosPlayStation;
DELIMITER $$
CREATE PROCEDURE obtenerJuegosPlayStation()
BEGIN
    SELECT DISTINCT j.nombre_juego, g.nombre_genero
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    INNER JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    INNER JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    INNER JOIN plataforma p ON pj.id_plataforma = p.id_plataforma
    WHERE p.nombre_plataforma = 'PlayStation';
END $$
DELIMITER ;

-- Ejercicio 4: Obtener el número de videojuegos lanzados en el año 2022.
-- (Se usa parámetro OUT para poder reutilizar el valor en el Ejercicio 5).
DROP PROCEDURE IF EXISTS contarJuegos2022;
DELIMITER $$
CREATE PROCEDURE contarJuegos2022(OUT p_num_juegos INT)
BEGIN
    SELECT COUNT(DISTINCT dj.id_juego) INTO p_num_juegos
    FROM desarrollador_juego dj
    INNER JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    WHERE pj.anio_lanzamiento = 2022;
END $$
DELIMITER ;

-- Ejercicio 5: Obtener el porcentaje de videojuegos lanzados en 2022 llamando
-- al procedimiento del ejercicio 4.
DROP PROCEDURE IF EXISTS porcentajeJuegos2022;
DELIMITER $$
CREATE PROCEDURE porcentajeJuegos2022()
BEGIN
    DECLARE v_juegos_2022 INT DEFAULT 0;
    DECLARE v_total_juegos INT DEFAULT 0;
    DECLARE v_porcentaje DECIMAL(5,2) DEFAULT 0;

    CALL contarJuegos2022(v_juegos_2022);
    SELECT COUNT(*) INTO v_total_juegos FROM juego;

    IF v_total_juegos > 0 THEN
        SET v_porcentaje = (v_juegos_2022 * 100.0) / v_total_juegos;
    END IF;

    SELECT v_porcentaje AS porcentaje_juegos_2022;
END $$
DELIMITER ;


-- ============================================================================
-- BLOQUE 2: PARÁMETROS IN, OUT E INOUT (Ejercicios 6 - 11)
-- ============================================================================

-- Ejercicio 6: Dos cadenas de entrada y una de salida con ambas concatenadas.
DROP PROCEDURE IF EXISTS concatenarCadenas;
DELIMITER $$
CREATE PROCEDURE concatenarCadenas(
    IN p_cadena1 VARCHAR(100),
    IN p_cadena2 VARCHAR(100),
    OUT p_resultado VARCHAR(200)
)
BEGIN
    SET p_resultado = CONCAT(p_cadena1, p_cadena2);
END $$
DELIMITER ;

-- Ejercicio 7: Recibir el nombre de un género y devolver el número de juegos.
DROP PROCEDURE IF EXISTS contarJuegosPorGenero;
DELIMITER $$
CREATE PROCEDURE contarJuegosPorGenero(
    IN p_nombre_genero VARCHAR(50),
    OUT p_num_juegos INT
)
BEGIN
    SELECT COUNT(*) INTO p_num_juegos
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    WHERE g.nombre_genero = p_nombre_genero;
END $$
DELIMITER ;

-- Ejercicio 8: Recibir el nombre de un juego y devolver en ese mismo parámetro
-- el nombre del juego concatenado con el nombre de su género.
DROP PROCEDURE IF EXISTS obtenerJuegoConGenero;
DELIMITER $$
CREATE PROCEDURE obtenerJuegoConGenero(INOUT p_juego_genero VARCHAR(260))
BEGIN
    SELECT CONCAT(j.nombre_juego, ' - ', g.nombre_genero) INTO p_juego_genero
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    WHERE j.nombre_juego = p_juego_genero
    LIMIT 1;
END $$
DELIMITER ;

-- Ejercicio 9: Recibir nombre de plataforma, año de inicio y año de fin, y
-- devolver el número de juegos publicados en ese rango.
DROP PROCEDURE IF EXISTS contarJuegosPlataformaAnios;
DELIMITER $$
CREATE PROCEDURE contarJuegosPlataformaAnios(
    IN p_nombre_plataforma VARCHAR(50),
    IN p_anio_inicio INT,
    IN p_anio_fin INT,
    OUT p_num_juegos INT
)
BEGIN
    SELECT COUNT(DISTINCT dj.id_juego) INTO p_num_juegos
    FROM desarrollador_juego dj
    INNER JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    INNER JOIN plataforma p ON pj.id_plataforma = p.id_plataforma
    WHERE p.nombre_plataforma = p_nombre_plataforma
      AND pj.anio_lanzamiento BETWEEN p_anio_inicio AND p_anio_fin;
END $$
DELIMITER ;

-- Ejercicio 10: Recibir el nombre de un desarrollador y devolver el número de
-- juegos que ha creado.
DROP PROCEDURE IF EXISTS contarJuegosDesarrollador;
DELIMITER $$
CREATE PROCEDURE contarJuegosDesarrollador(
    IN p_nombre_desarrollador VARCHAR(100),
    OUT p_num_juegos INT
)
BEGIN
    SELECT COUNT(DISTINCT dj.id_juego) INTO p_num_juegos
    FROM desarrollador_juego dj
    INNER JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    WHERE d.nombre_desarrollador = p_nombre_desarrollador;
END $$
DELIMITER ;

-- Ejercicio 11: Recibir el ID de un desarrollador y actualizar su nombre.
DROP PROCEDURE IF EXISTS actualizarNombreDesarrollador;
DELIMITER $$
CREATE PROCEDURE actualizarNombreDesarrollador(
    IN p_id_desarrollador INT,
    IN p_nuevo_nombre VARCHAR(100)
)
BEGIN
    UPDATE desarrollador
    SET nombre_desarrollador = p_nuevo_nombre
    WHERE id_desarrollador = p_id_desarrollador;
END $$
DELIMITER ;