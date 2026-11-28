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

-- ============================================================================
-- BLOQUE 3: INSTRUCCIONES CONDICIONALES IF Y CASE (Ejercicios 12 - 17)
-- ============================================================================

-- Ejercicio 12: Recibir un mes (1-12) y devolver el trimestre correspondiente.
DROP PROCEDURE IF EXISTS obtenerTrimestre;
DELIMITER $$
CREATE PROCEDURE obtenerTrimestre(
    IN p_mes INT,
    OUT p_trimestre VARCHAR(30)
)
BEGIN
    IF p_mes BETWEEN 1 AND 3 THEN
        SET p_trimestre = 'Primer trimestre';
    ELSEIF p_mes BETWEEN 4 AND 6 THEN
        SET p_trimestre = 'Segundo trimestre';
    ELSEIF p_mes BETWEEN 7 AND 9 THEN
        SET p_trimestre = 'Tercer trimestre';
    ELSEIF p_mes BETWEEN 10 AND 12 THEN
        SET p_trimestre = 'Cuarto trimestre';
    ELSE
        SET p_trimestre = 'Mes no válido';
    END IF;
END $$
DELIMITER ;

-- Ejercicio 13: Recibir desarrollador y plataforma, y devolver un texto con el
-- número de juegos realizados o 'No ha desarrollado ninguno'.
DROP PROCEDURE IF EXISTS contarJuegosDesarrolladorPlataforma;
DELIMITER $$
CREATE PROCEDURE contarJuegosDesarrolladorPlataforma(
    IN p_nombre_desarrollador VARCHAR(100),
    IN p_nombre_plataforma VARCHAR(50),
    OUT p_mensaje VARCHAR(150)
)
BEGIN
    DECLARE v_num_juegos INT DEFAULT 0;

    SELECT COUNT(DISTINCT dj.id_juego) INTO v_num_juegos
    FROM desarrollador d
    INNER JOIN desarrollador_juego dj ON d.id_desarrollador = dj.id_desarrollador
    INNER JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    INNER JOIN plataforma p ON pj.id_plataforma = p.id_plataforma
    WHERE d.nombre_desarrollador = p_nombre_desarrollador
      AND p.nombre_plataforma = p_nombre_plataforma;

    IF v_num_juegos = 0 THEN
        SET p_mensaje = 'No ha desarrollado ninguno';
    ELSE
        SET p_mensaje = CONCAT('Ha desarrollado ', v_num_juegos, ' juego(s)');
    END IF;
END $$
DELIMITER ;

-- Ejercicio 14 (Forma 1 - con IF): Edad recomendada según el género del juego.
DROP PROCEDURE IF EXISTS obtenerEdadRecomendadaIf;
DELIMITER $$
CREATE PROCEDURE obtenerEdadRecomendadaIf(
    IN p_nombre_juego VARCHAR(200),
    OUT p_edad_recomendada INT
)
BEGIN
    DECLARE v_genero VARCHAR(50);

    SELECT g.nombre_genero INTO v_genero
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    WHERE j.nombre_juego = p_nombre_juego
    LIMIT 1;

    IF v_genero = 'Estrategia' THEN
        SET p_edad_recomendada = 7;
    ELSEIF v_genero = 'MOBA' THEN
        SET p_edad_recomendada = 13;
    ELSEIF v_genero = 'ARPG' THEN
        SET p_edad_recomendada = 16;
    ELSEIF v_genero = 'Mundo abierto' THEN
        SET p_edad_recomendada = 18;
    ELSE
        SET p_edad_recomendada = NULL;
    END IF;
END $$
DELIMITER ;

-- Ejercicio 14 (Forma 2 - con CASE / SWITCH): Edad recomendada según género.
DROP PROCEDURE IF EXISTS obtenerEdadRecomendadaCase;
DELIMITER $$
CREATE PROCEDURE obtenerEdadRecomendadaCase(
    IN p_nombre_juego VARCHAR(200),
    OUT p_edad_recomendada INT
)
BEGIN
    DECLARE v_genero VARCHAR(50);

    SELECT g.nombre_genero INTO v_genero
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    WHERE j.nombre_juego = p_nombre_juego
    LIMIT 1;

    CASE v_genero
        WHEN 'Estrategia' THEN SET p_edad_recomendada = 7;
        WHEN 'MOBA' THEN SET p_edad_recomendada = 13;
        WHEN 'ARPG' THEN SET p_edad_recomendada = 16;
        WHEN 'Mundo abierto' THEN SET p_edad_recomendada = 18;
        ELSE SET p_edad_recomendada = NULL;
    END CASE;
END $$
DELIMITER ;

-- Ejercicio 15: Número de juegos desarrollados para una plataforma hasta un año.
DROP PROCEDURE IF EXISTS contarJuegosPlataformaHastaAnio;
DELIMITER $$
CREATE PROCEDURE contarJuegosPlataformaHastaAnio(
    IN p_nombre_plataforma VARCHAR(50),
    IN p_anio INT,
    OUT p_resultado VARCHAR(150)
)
BEGIN
    DECLARE v_num_juegos INT DEFAULT 0;

    SELECT COUNT(DISTINCT dj.id_juego) INTO v_num_juegos
    FROM desarrollador_juego dj
    INNER JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    INNER JOIN plataforma p ON pj.id_plataforma = p.id_plataforma
    WHERE p.nombre_plataforma = p_nombre_plataforma
      AND pj.anio_lanzamiento <= p_anio;

    IF v_num_juegos = 0 THEN
        SET p_resultado = CONCAT('No hay juegos para la plataforma ', p_nombre_plataforma, ' antes del año ', p_anio);
    ELSE
        SET p_resultado = CAST(v_num_juegos AS CHAR);
    END IF;
END $$
DELIMITER ;

-- Ejercicio 16 (Forma 1 - con IF): Clasificar juego según plataformas ('Pocas', 'Algunas', 'Muchas').
DROP PROCEDURE IF EXISTS clasificarPlataformasJuegoIf;
DELIMITER $$
CREATE PROCEDURE clasificarPlataformasJuegoIf(
    IN p_nombre_juego VARCHAR(200),
    OUT p_mensaje VARCHAR(20)
)
BEGIN
    DECLARE v_num_plataformas INT DEFAULT 0;

    SELECT COUNT(DISTINCT pj.id_plataforma) INTO v_num_plataformas
    FROM juego j
    INNER JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    INNER JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    WHERE j.nombre_juego = p_nombre_juego;

    IF v_num_plataformas <= 1 THEN
        SET p_mensaje = 'Pocas';
    ELSEIF v_num_plataformas = 2 THEN
        SET p_mensaje = 'Algunas';
    ELSE
        SET p_mensaje = 'Muchas';
    END IF;
END $$
DELIMITER ;

-- Ejercicio 16 (Forma 2 - con CASE / SWITCH): Clasificar juego según plataformas.
DROP PROCEDURE IF EXISTS clasificarPlataformasJuegoCase;
DELIMITER $$
CREATE PROCEDURE clasificarPlataformasJuegoCase(
    IN p_nombre_juego VARCHAR(200),
    OUT p_mensaje VARCHAR(20)
)
BEGIN
    DECLARE v_num_plataformas INT DEFAULT 0;

    SELECT COUNT(DISTINCT pj.id_plataforma) INTO v_num_plataformas
    FROM juego j
    INNER JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    INNER JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    WHERE j.nombre_juego = p_nombre_juego;

    CASE
        WHEN v_num_plataformas <= 1 THEN SET p_mensaje = 'Pocas';
        WHEN v_num_plataformas = 2 THEN SET p_mensaje = 'Algunas';
        ELSE SET p_mensaje = 'Muchas';
    END CASE;
END $$
DELIMITER ;

-- Ejercicio 17: Añadir campo 'edad_recomendada' y actualizar según género.
ALTER TABLE juego ADD COLUMN edad_recomendada INT;

DROP PROCEDURE IF EXISTS actualizarEdadRecomendada;
DELIMITER $$
CREATE PROCEDURE actualizarEdadRecomendada(IN p_nombre_juego VARCHAR(200))
BEGIN
    DECLARE v_genero VARCHAR(50);
    DECLARE v_edad INT;

    SELECT g.nombre_genero INTO v_genero
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    WHERE j.nombre_juego = p_nombre_juego
    LIMIT 1;

    IF v_genero = 'Estrategia' THEN
        SET v_edad = 7;
    ELSEIF v_genero = 'MOBA' THEN
        SET v_edad = 13;
    ELSEIF v_genero = 'ARPG' THEN
        SET v_edad = 16;
    ELSEIF v_genero = 'Mundo abierto' THEN
        SET v_edad = 18;
    ELSE
        SET v_edad = NULL;
    END IF;

    UPDATE juego
    SET edad_recomendada = v_edad
    WHERE nombre_juego = p_nombre_juego;
END $$
DELIMITER ;


-- ============================================================================
-- BLOQUE 4: FUNCIONES DE CONTROL DE FLUJO (Ejercicios 18 - 24)
-- ============================================================================

-- Ejercicio 18: Mostrar juegos, edad recomendada y rango ('Adultos' >= 18 u 'Otros').
DROP PROCEDURE IF EXISTS mostrarRangoEdadJuegos;
DELIMITER $$
CREATE PROCEDURE mostrarRangoEdadJuegos()
BEGIN
    SELECT
        nombre_juego,
        edad_recomendada,
        IF(edad_recomendada >= 18, 'Adultos', 'Otros') AS rango_edad
    FROM juego;
END $$
DELIMITER ;

-- Ejercicio 19: Mostrar juego, desarrollador, plataforma, año y antigüedad.
DROP PROCEDURE IF EXISTS mostrarAntiguedadJuegos;
DELIMITER $$
CREATE PROCEDURE mostrarAntiguedadJuegos()
BEGIN
    SELECT
        j.nombre_juego,
        d.nombre_desarrollador,
        p.nombre_plataforma,
        pj.anio_lanzamiento,
        CASE
            WHEN pj.anio_lanzamiento <= 2015 THEN 'Antiguo'
            WHEN pj.anio_lanzamiento BETWEEN 2016 AND 2020 THEN 'Moderno'
            ELSE 'Nuevo'
        END AS rango_antiguedad
    FROM juego j
    INNER JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    INNER JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    INNER JOIN plataforma_juego pj ON dj.id_des_juego = pj.id_desarrollador_juego
    INNER JOIN plataforma p ON pj.id_plataforma = p.id_plataforma;
END $$
DELIMITER ;

-- Ejercicio 20: Mensaje con el número de juegos de un desarrollador y un género.
DROP PROCEDURE IF EXISTS resumenJuegosDesarrolladorGenero;
DELIMITER $$
CREATE PROCEDURE resumenJuegosDesarrolladorGenero(
    IN p_nombre_desarrollador VARCHAR(100),
    IN p_nombre_genero VARCHAR(50),
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_num_juegos INT DEFAULT 0;

    SELECT COUNT(DISTINCT j.id_juego) INTO v_num_juegos
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    INNER JOIN desarrollador_juego dj ON j.id_juego = dj.id_juego
    INNER JOIN desarrollador d ON dj.id_desarrollador = d.id_desarrollador
    WHERE d.nombre_desarrollador = p_nombre_desarrollador
      AND g.nombre_genero = p_nombre_genero;

    SET p_mensaje = IF(
        v_num_juegos > 0,
        CONCAT('El desarrollador ', p_nombre_desarrollador, ' ha creado ', v_num_juegos, ' juegos del género ', p_nombre_genero),
        CONCAT('El desarrollador ', p_nombre_desarrollador, ' no ha desarrollado ningún juego del género ', p_nombre_genero)
    );
END $$
DELIMITER ;

-- Ejercicio 21: Mostrar nombre de juegos y edad recomendada (99 si es NULL).
DROP PROCEDURE IF EXISTS mostrarJuegosEdadPorDefecto;
DELIMITER $$
CREATE PROCEDURE mostrarJuegosEdadPorDefecto()
BEGIN
    SELECT
        nombre_juego,
        IFNULL(edad_recomendada, 99) AS edad_recomendada
    FROM juego;
END $$
DELIMITER ;

-- Ejercicio 22: Actualizar edad_recomendada usando CASE dentro del UPDATE.
DROP PROCEDURE IF EXISTS actualizarEdadRecomendadaCase;
DELIMITER $$
CREATE PROCEDURE actualizarEdadRecomendadaCase(IN p_nombre_juego VARCHAR(200))
BEGIN
    UPDATE juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero
    SET j.edad_recomendada = CASE g.nombre_genero
        WHEN 'Estrategia' THEN 7
        WHEN 'MOBA' THEN 13
        WHEN 'ARPG' THEN 16
        WHEN 'Mundo abierto' THEN 18
        ELSE j.edad_recomendada
    END
    WHERE j.nombre_juego = p_nombre_juego;
END $$
DELIMITER ;

-- Ejercicio 23: Actualizar edad_recomendada solo si actualmente es NULL.
DROP PROCEDURE IF EXISTS actualizarEdadSiNula;
DELIMITER $$
CREATE PROCEDURE actualizarEdadSiNula(
    IN p_nombre_juego VARCHAR(200),
    IN p_edad_recomendada INT
)
BEGIN
    UPDATE juego
    SET edad_recomendada = IFNULL(edad_recomendada, p_edad_recomendada)
    WHERE nombre_juego = p_nombre_juego;
END $$
DELIMITER ;

-- Ejercicio 24: Mostrar juegos y su género, mostrando NULL si coincide con el parámetro.
DROP PROCEDURE IF EXISTS mostrarJuegosOcultandoGenero;
DELIMITER $$
CREATE PROCEDURE mostrarJuegosOcultandoGenero(IN p_nombre_genero VARCHAR(50))
BEGIN
    SELECT
        j.nombre_juego,
        NULLIF(g.nombre_genero, p_nombre_genero) AS nombre_genero
    FROM juego j
    INNER JOIN genero g ON j.id_genero = g.id_genero;
END $$
DELIMITER ;